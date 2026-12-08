#--#
# Copyright: (c) 2006-2026 The LogiLogi Foundation <foundation@logilogi.org>
#
# License:
#   This file is part of the LogLog program. LogLog is Free Software.
#   You can run/distribute/modify LogLog under the terms of the GNU Affero
#   General Public License version 3. The Affero GPL states that running a
#   modified version or a derivative work also requires you to make the source
#   code of that work available to everyone that can interact with it. We
#   chose the Affero GPL to ensure that LogLog remains open and libre
#   (doc/LICENSE contains the full text of the legally binding license).
#++#

require "test_helper"

class SqliteBackupTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  # A database of its own, outside of the transaction of the tests (VACUUM
  # can't run inside one)
  class Scratch < ActiveRecord::Base # rubocop:disable Rails/ApplicationRecord -- a connection of its own
    self.abstract_class = true
  end

  setup do
    @tmp = Pathname.new(Dir.mktmpdir)
    Scratch.establish_connection(adapter: "sqlite3", database: @tmp.join("scratch.sqlite3").to_s)
    @connection = Scratch.lease_connection
    @connection.execute("CREATE TABLE notes (text TEXT)")
    @connection.execute("INSERT INTO notes VALUES ('kept')")
    @dir = @tmp.join("backups")
  end

  teardown do
    Scratch.remove_connection
    FileUtils.rm_rf(@tmp)
  end

  def backup(**)
    SqliteBackup.new(dir: @dir, prefix: "test_db", connection: @connection, **).run
  end

  test "makes a gzipped copy that only its owner can read" do
    path = backup
    assert_match(/test_db-\d{4}-\d\d-\d\d_\d{6}\.sqlite3\.gz\z/, path.to_s)
    assert_equal 0o600, path.stat.mode & 0o777
    assert_equal 0o700, @dir.stat.mode & 0o777
    # nothing else is left behind
    assert_equal([ path.basename.to_s ], @dir.children.map { it.basename.to_s })

    restored = @tmp.join("restored.sqlite3")
    File.binwrite(restored, Zlib::GzipReader.open(path, &:read))
    db = SQLite3::Database.new(restored.to_s)
    assert_equal [ [ "kept" ] ], db.execute("SELECT text FROM notes")
  ensure
    db&.close
  end

  test "removes backups older than keep_days" do
    old = @dir.tap(&:mkpath).join("test_db-2020-01-01_000000.sqlite3.gz")
    FileUtils.touch(old, mtime: 40.days.ago.to_time)
    recent = @dir.join("test_db-2026-01-01_000000.sqlite3.gz")
    FileUtils.touch(recent, mtime: 2.days.ago.to_time)
    other = @dir.join("other-2020-01-01_000000.sqlite3.gz")
    FileUtils.touch(other, mtime: 40.days.ago.to_time)

    backup(keep_days: 30)
    assert_not old.exist?
    assert recent.exist?
    assert other.exist?, "backups of other databases stay"
  end

  test "leaves nothing half-made when it fails" do
    @dir.mkpath
    failing = Class.new(SqliteBackup) do
      def compress(_from, to)
        File.write(to, "half")
        raise IOError, "disk full"
      end
    end
    assert_raises(IOError) { failing.new(dir: @dir, prefix: "test_db", connection: @connection).run }
    assert_empty @dir.children
  end
end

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

require "zlib"

# A gzipped copy of the SQLite database, made while the site keeps running,
# into a directory that only its owner can read. Copies older than keep_days
# are removed. Restore one by stopping the site and unzipping it over
# storage/production.sqlite3.
class SqliteBackup
  attr_reader :dir, :prefix, :keep_days

  def initialize(dir:, prefix:, keep_days: 30, connection: ActiveRecord::Base.lease_connection)
    @dir = Pathname.new(dir).expand_path
    @prefix = prefix
    @keep_days = keep_days
    @connection = connection
  end

  # Returns the path of the backup.
  def run
    dir.mkpath
    dir.chmod(0o700)
    path = dir.join("#{prefix}-#{Time.current.strftime('%F_%H%M%S')}.sqlite3.gz")
    copy = dir.join(".#{path.basename('.gz')}.part")
    part = Pathname.new("#{path}.part")
    begin
      # A consistent copy, also while the site is writing
      @connection.execute("VACUUM INTO #{@connection.quote(copy.to_s)}")
      compress(copy, part)
      # Only a finished backup gets its real name
      part.rename(path)
    ensure
      copy.delete if copy.exist?
      part.delete if part.exist?
    end
    remove_old
    path
  end

  private

    def compress(from, to)
      File.open(to, "wb", perm: 0o600) do |file|
        Zlib::GzipWriter.wrap(file, Zlib::BEST_COMPRESSION) { |gzip| IO.copy_stream(from, gzip) }
      end
    end

    def remove_old
      dir.glob("#{prefix}-*.sqlite3.gz").each do |old|
        old.delete if old.mtime < keep_days.days.ago
      end
    end
end

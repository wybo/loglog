namespace :db do
  desc "Backs up the database to BACKUP_DIR (default storage/backups) as a gzipped SQLite file, " \
       "keeping KEEP_DAYS (default 30) days of backups"
  task backup: :environment do
    dir = Pathname.new(ENV["BACKUP_DIR"].presence || Rails.root.join("storage/backups")).expand_path
    keep_days = (ENV["KEEP_DAYS"].presence || 30).to_i
    dir.mkpath

    prefix = "loglog_#{Rails.env}"
    path = dir.join("#{prefix}-#{Time.current.strftime('%F_%H%M%S')}.sqlite3")
    # A consistent copy, also while the site is running
    ActiveRecord::Base.connection.execute("VACUUM INTO #{ActiveRecord::Base.connection.quote(path.to_s)}")
    sh "gzip", "-9", path.to_s, verbose: false
    puts "Backed up to #{path}.gz"

    dir.glob("#{prefix}-*.sqlite3.gz").each do |old|
      old.delete if old.mtime < keep_days.days.ago
    end
  end
end

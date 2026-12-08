namespace :db do
  desc "Backs up the database to BACKUP_DIR (default storage/backups) as a gzipped SQLite file, " \
       "keeping KEEP_DAYS (default 30) days of backups"
  task backup: :environment do
    dir = ENV["BACKUP_DIR"].presence || Rails.root.join("storage/backups")
    keep_days = (ENV["KEEP_DAYS"].presence || 30).to_i
    path = SqliteBackup.new(dir:, prefix: "loglog_#{Rails.env}", keep_days:).run
    puts "Backed up to #{path}"
  end
end

namespace :db do
  namespace :dev do
    desc "Creates the development & test-db & populates it with the fixtures"
    task :create do
      # create, migrate, load & fill the development-db
      sh "rake db:create RAILS_ENV=development --trace"
      sh "rake db:migrate RAILS_ENV=development --trace"
      sh "rake db:fixtures:load RAILS_ENV=development --trace"
      # create, migrate, load & fill the test-db...
      sh "rake db:create RAILS_ENV=test --trace"
      sh "rake db:migrate RAILS_ENV=test --trace"
      sh "rake db:fixtures:load RAILS_ENV=test --trace"
    end

    desc "Drops the development- & test-db's and then calls db:dev to re-" +
        "create them"
    task :redo do
      Rake::Task["db:dev:drop"].invoke
      Rake::Task["db:dev:create"].invoke
    end

    task :drop do
      begin
        Rake::Task["db:drop"].invoke
      rescue
        puts "The development-db did not exist already (no problem for first" +
            " initialization)"
      end
      # & now also drop the test-database...
      begin
        sh "rake db:drop RAILS_ENV=test"
      rescue
        puts "NOTE: A rake-sub-process aborted, but this was because the" +
            " test-db did not exist already and that\'s no problem"
      end
    end
  end

  desc "NOTE: Required! Creates the db and loads the config and main-page." +
      " WARNING: Overwrites old content"
  task :initialize do
    Rake::Task["db:drop"].invoke
    Rake::Task["db:create"].invoke
    Rake::Task["db:schema:load"].invoke
    Rake::Task["db:fixtures:load"].invoke
  end

  namespace :sessions do
    desc "Cleans out sessions older than 10 days"
    task :clean => :environment do
      ActiveRecord::Base.connection.execute(
          "DELETE FROM #{session_table_name}" +
          " WHERE updated_at < '#{10.days.ago.to_s(:db)}'")
    end
  end
end

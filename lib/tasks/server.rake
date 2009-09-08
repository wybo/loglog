namespace :server do
  namespace :production do
    desc "For views and controllers, restarts the production-server"
    task :deploy do
      sh "cap global:deploy -S stage=production"
    end

    desc "Runs migrations and restarts the daemons & the production-server"
    task :deploy_full do
      sh "cap global:deploy:full -S stage=production"
    end

    desc "Restarts the production-server"
    task :restart do
      sh "cap global:server:restart -S stage=production"
    end
  end

  namespace :doc do
    desc "Updates the docs on LogiLogi.org"
    task :upload do
      raise 'USER must be set' if ENV['USER'].nil?
      sh "rake doc:clobber_app;" +
         "rake doc:clobber_plugins;" +
         "rake doc:app;" +
         "rake doc:plugins:body_builder;" + 
         "rake doc:plugins:magick_corners;" + 
         "rake doc:plugins:thorny_form" do |ok, res|
        if ok
          sh "rsync -a --delete doc/ #{ENV['USER']}@logilogi.org:" +
              "/var/www/logilogi/en/current/public/pub/projects/loglog/doc"
        else
          puts res.to_s
        end
      end
    end
  end

  namespace :maintenance do
    desc "Runs daily maintenance tasks, like backups, cleaning cache and" +
        " sessions. Pass in options for sub-tasks"
    task :daily do
      Rake::Task["server:db:backup"].invoke
      Rake::Task["pub:cache:clear"].invoke
      Rake::Task["db:sessions:clean"].invoke
    end
  end

  namespace :db do
    desc "Backups the database, to be ran on the server"
    task :backup => :environment do
      Dir.chdir(File.join(RAILS_ROOT,"db","backup"))
      raise 'USER and PASSWORD must be set' if ENV['USER'].nil? or ENV['PASSWORD'].nil?
      database = Rails::Configuration.new.database_configuration[RAILS_ENV]["database"]
      sh "rm -f logilogi.sql"
      sh "mysqldump -u #{ENV['USER']} --password=#{ENV['PASSWORD']} " +
          "#{database} > logilogi.sql"
    end
  end

  namespace :webstat do
    desc "Generates the webstats for logilogi"
    task :update do
      # TODO fix for multilang
      lock_file = "tmp/logilogi_statting"
      raise 'Already running, remove lockfile' if File.exists?(lock_file)
      FileUtils.touch(lock_file)
      sh "export LOGFILE=/var/www/logilogi/en/current/log/access.log; " + 
         "/usr/lib/cgi-bin/awstats.pl -config=logilogi.org -update > /dev/null; " +
         "/usr/local/lib/cgi-bin/awstats_buildstaticpages.pl -config=logilogi.org" +
         " -awstatsprog=/usr/lib/cgi-bin/awstats.pl" +
         " -dir=/var/www/logilogi/en/current/public/pub/webstat -diricons=/pub/webstat/icon > /dev/null;"
      FileUtils.rm(lock_file)
    end
  end
end

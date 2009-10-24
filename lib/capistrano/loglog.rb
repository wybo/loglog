namespace :loglog do
  ### Filters

  after "deploy:setup", "loglog:setup_chown_base", 
      "loglog:setup_extra_shared", "loglog:setup_chown_to_www_data"
  after "deploy:finalize_update", "loglog:update_extra_shared", "loglog:update_chown_to_www_data"
  before "deploy:rollback_code", "loglog:rollback_chowns"

  ### Constants

  # Dirs in addition to log, public/system and pids that are linked to
  EXTRA_SHARED_DIRS = [
      "tmp/sockets",
      "db/backup",
      "public/pub"
    ]

  # Created inside shared, access via linked upper dir (or files)
  NON_LINKED_SHARED_DIRS = [
      "config",
      "log/awstats",
      "public/pub/webstat"
    ]

  # Copied from something.rb.tmpl to something.rb
  SHARED_TEMPLATE_FILES = [
      "config/config.rb",
      "config/database.yml",
      "config/mongrel_cluster.yml"
    ]

  # Chowned inside shared
  CHOWN_WWW_DATA_DIRS = [
      "tmp/sockets",
      "public/pub/webstat",
      "log",
      "pids"
    ]

  # Chowned inside the release, not linked
  UPDATE_CHOWN_WWW_DATA = [
      "public/javascripts",
      "public/do",
      "tmp",
      "db/schema.rb"
    ]

  ### Tasks

  desc "Updates and restarts the production-server"
  namespace :deploy do
    desc "Updates controllers and views and restarts"
    task :default do
      find_and_execute_task("loglog:deploy:default_no_webserver_restart")
      find_and_execute_task("loglog:server:restart")
    end

    task :default_no_webserver_restart do
      find_and_execute_task("loglog:deploy:update")
      find_and_execute_task("loglog:mongrels:restart")
    end

    desc "Updates, executes migrations and restarts"
    task :full do
      find_and_execute_task("loglog:deploy:full_no_webserver_restart")
      find_and_execute_task("loglog:server:restart")
    end

    task :full_no_webserver_restart do
      find_and_execute_task("loglog:deploy:update")
      find_and_execute_task("loglog:deploy:migrate")
      find_and_execute_task("loglog:mongrels:restart")
    end

    desc "Initializes a new install"
    task :new do
      find_and_execute_task("deploy:setup")
      find_and_execute_task("deploy:update")
    end

    desc "Updates the code, and cleans up, no server or deamons restart"
    task :update do
      find_and_execute_task("deploy:update")
      find_and_execute_task("deploy:cleanup")
    end

    desc "Migrates the production-database"
    task :migrate do
      as = fetch(:runner, "app")
      via = fetch(:run_method, :sudo)
      begin
        invoke_command "sh -c 'cd #{current_path}; rake db:migrate RAILS_ENV=production'",
            :via => via, :as => as
      rescue
        puts $!
      end
    end
  end

  namespace :server do
    desc "Restarts the webserver and the mongrels"
    task :restart, :roles => :app do
      find_and_execute_task("loglog:mongrels:restart")
      find_and_execute_task("loglog:webserver:restart")
    end
  end

  namespace :mongrels do
    desc "Restarts the server"
    task :restart, :roles => :app do
      find_and_execute_task("deploy:restart")
    end
  end

  namespace :webserver do
    desc "Restarts the webserver"
    task :restart, :roles => :app do
      via = as = fetch(:run_method, :sudo)
      invoke_command "/etc/init.d/lighttpd restart",
          :via => via
    end
  end

  namespace :db do
    task :redo do
      as = fetch(:runner, "app")
      via = fetch(:run_method, :sudo)
      invoke_command "sh -c 'cd #{current_path}; rake db:dev:redo'",
          :via => via, :as => as
      invoke_command "sh -c 'cd #{current_path}; rake db:initialize'",
          :via => via, :as => as
    end
  end

  task :rollback_chowns do
    temp_runner = runner
    set :runner, remote_user
    update_chown_to_www_data
    set :runner, temp_runner
  end

  ### Functions

  def run_chown_data(dir_file, path = shared_path)
    runner = fetch(:runner, "app")
    invoke_command "#{try_sudo} chown -R #{runner}:#{runner} #{path}/#{dir_file}"
  end

  ### Filter-functions

  task :setup_chown_base do
    via = fetch(:run_method, :sudo)
    run "#{try_sudo} chown -R #{remote_user}:#{remote_user} #{deploy_to}"
  end

  task :setup_extra_shared do
    (EXTRA_SHARED_DIRS + NON_LINKED_SHARED_DIRS).each do |dir|
      run "mkdir -p #{shared_path}/#{dir}"
    end
  end

  task :setup_chown_to_www_data do
    CHOWN_WWW_DATA_DIRS.each do |dir|
      run_chown_data(dir)
    end
  end

  task :update_extra_shared do
    EXTRA_SHARED_DIRS.each do |dir|
      run <<-CMD
        rm -rf #{latest_release}/#{dir} &&
        ln -s #{shared_path}/#{dir} #{latest_release}/#{dir}
      CMD
    end
    SHARED_TEMPLATE_FILES.each do |file|
      run "if [ ! -e #{shared_path}/#{file} ]; " +
          "then cp #{latest_release}/#{file}.tmpl #{shared_path}/#{file}; fi"
      run "ln -s #{shared_path}/#{file} #{latest_release}/#{file}"
    end
  end

  task :update_chown_to_www_data do
    UPDATE_CHOWN_WWW_DATA.each do |dir_file|
      run_chown_data(dir_file, latest_release)
    end
  end
end

namespace :global do
  ### Tasks

  desc "Updates and restarts for all languages"
  namespace :deploy do
    desc "Updates the code and restarts"
    task :default do
      find_and_execute_task("logilogi:deploy:default_no_webserver_restart")
      find_and_execute_task("logilogi:webserver:restart")
    end

    desc "Updates, executes migrations / rebuilds the db (only for edge stage) and restarts daemons"
    task :full do
      default
      find_and_execute_task("logilogi:deploy:full_no_webserver_restart")
      find_and_execute_task("logilogi:webserver:restart")
    end
  end

  desc "Does a checkout to the remote_checkout_to dir. Mainly internal use"
  task :remote_checkout do
    run "cd #{remote_checkout_to}; svn update"
  end

  namespace :server do
    task :restart do
      find_and_execute_task("logilogi:mongrels:restart")
      find_and_execute_task("logilogi:webserver:restart")
    end
  end
end

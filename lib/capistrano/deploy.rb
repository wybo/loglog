# Overrided to make non-root

namespace :deploy do
  task :start, :roles => :app do
    as = fetch(:runner, "app")
    via = fetch(:run_method, :sudo)
    invoke_command "sh -c 'cd #{current_path}; rake mongrel:start'",
        :via => via, :as => as
  end

  task :stop, :roles => :app do
    as = fetch(:runner, "app")
    via = fetch(:run_method, :sudo)
    invoke_command "sh -c 'cd #{current_path}; rake mongrel:stop'",
        :via => via, :as => as
  end

  task :restart do
    find_and_execute_task("deploy:stop")
    find_and_execute_task("deploy:start")
  end

  # Overrided to allow for chowning before rollback.
  task :update_code, :except => { :no_release => true } do
    on_rollback { rollback_code }
    strategy.deploy!
    finalize_update
  end
end

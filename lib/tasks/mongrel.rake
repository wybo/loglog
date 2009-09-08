namespace :mongrel do
  desc "Restarts the mongrel cluster"
  task :restart => :environment do
    sh "mongrel_rails cluster::stop -C " +
        File.join(RAILS_ROOT, 'config', 'mongrel_cluster.yml') +
        " && mongrel_rails cluster::start -C " +
        File.join(RAILS_ROOT, 'config', 'mongrel_cluster.yml')
  end

  desc "Starts the mongrel cluster"
  task :start => :environment do
    sh "mongrel_rails cluster::start -C " +
        File.join(RAILS_ROOT, 'config', 'mongrel_cluster.yml')
  end

  desc "Stops the mongrel cluster"
  task :stop => :environment do
    sh "mongrel_rails cluster::stop -C " + 
        File.join(RAILS_ROOT, 'config', 'mongrel_cluster.yml')
  end
end

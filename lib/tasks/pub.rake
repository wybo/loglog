namespace :pub do
  namespace :cache do
    desc "Clears the public cache"
    task :clear do
      sh "rm -rf public/pub/cache/*"
    end
  end
end

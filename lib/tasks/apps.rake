namespace :apps do
  desc "Adds an app that can send messages (NAME=enll EMAIL=...) and prints its API key, " \
       "which goes into the log_log_api_key of its LogiLogi"
  task create: :environment do
    app = App.create!(name: ENV.fetch("NAME"), email: ENV.fetch("EMAIL"))
    puts "#{app.name}: #{app.api_key}"
  end

  desc "Lists the apps with their API keys"
  task list: :environment do
    App.order(:name).each { puts "#{it.name} (#{it.email}): #{it.api_key}" }
  end

  desc "Gives the app NAME a new API key, and prints it"
  task regenerate_key: :environment do
    app = App.find_by!(name: ENV.fetch("NAME"))
    app.regenerate_single_access_token
    puts "#{app.name}: #{app.api_key}"
  end
end

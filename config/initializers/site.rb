# The names and texts of the site, from config/config.rb (made from
# config/config.rb.tmpl), which is kept out of git so each server can have
# its own.
site_config = Rails.root.join("config/config.rb")
site_config = Rails.root.join("config/config.rb.tmpl") unless site_config.exist?
load site_config.to_s

source "https://rubygems.org"

# The same versions as LogiLogi, which sends its messages here
gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "sqlite3", ">= 2.1"
gem "puma", ">= 5.0"

# Messages can also be read and sent as XML, like ActiveResource used to
gem "activemodel-serializers-xml"
gem "rexml"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :test do
  gem "rails-controller-testing"
  gem "simplecov", require: false
end

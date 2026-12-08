#--#
# Copyright: (c) 2009-2026 The LogiLogi Foundation <foundation@logilogi.org>
#
# License:
#   This file is part of the LogLog program. LogLog is Free Software.
#   You can run/distribute/modify LogLog under the terms of the GNU Affero
#   General Public License version 3. The Affero GPL states that running a
#   modified version or a derivative work also requires you to make the source
#   code of that work available to everyone that can interact with it. We
#   chose the Affero GPL to ensure that LogLog remains open and libre
#   (doc/LICENSE contains the full text of the legally binding license).
#++#

ENV["RAILS_ENV"] ||= "test"

# Measures what the tests cover with COVERAGE=1, the report is in coverage/
if ENV["COVERAGE"]
  require "simplecov"
  SimpleCov.start "rails" do
    enable_coverage :branch
  end
end

require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  fixtures :all
end

class ActionController::TestCase
  setup do
    @request.host = "log.logilogi.org"
  end

  # Sends the API key of the app the way ActiveResource does: as the user name
  # of HTTP Basic authentication, with an empty password.
  def login(app)
    app = apps(app) if app.is_a?(Symbol)
    @request.headers["Authorization"] = ActionController::HttpAuthentication::Basic.encode_credentials(app.api_key, "")
  end
end

#--#
# Copyright: (c) 2006-2026 The LogiLogi Foundation <foundation@logilogi.org>
#
# License:
#   This file is part of the LogLog program. LogiLogi is Free Software.
#   You can run/distribute/modify LogLog under the terms of the GNU Affero
#   General Public License version 3. The Affero GPL states that running a
#   modified version or a derivative work also requires you to make the source
#   code of that work available to everyone that can interact with it. We
#   chose the Affero GPL to ensure that LogLog remains open and libre
#   (doc/LICENSE contains the full text of the legally binding license).
#++#

class ApplicationController < ActionController::Base
  layout "main"

  before_action :page_name

  private

    def find_app
      @app = App.find_by!(name: params.expect(:app_id))
    end

    def find_channel
      @channel = @app.channels.find_or_build_by_name(params[:channel_id])
    end

    # The app whose API key was sent (as the user name of HTTP Basic
    # authentication, as ActiveResource does), or nil.
    def current_app
      return @current_app if defined?(@current_app)

      @current_app = authenticate_with_http_basic { |api_key, _password| App.authenticate(api_key) }
    end

    def page_name
      @page_name = "#{params[:controller]} #{params[:action]}".titleize
    end
end

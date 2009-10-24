#--#
# Copyright: (c) 2006-2009 The LogiLogi Foundation <foundation@logilogi.org>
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
  helper :all # include all helpers, all the time
  protect_from_forgery # See ActionController::RequestForgeryProtection for details

  def find_app
    @app = App.find_by_name(params[:app_id])
  end

  def find_channel
    @channel = @app.channels.find_or_build_by_name(params[:channel_id])
  end

  # Returns the current app session, see authlogic.
  #
  def current_app_session
    return @current_app_session if defined?(@current_app_session)
    @current_app_session = AppSession.find
  end

  # Returns the logged in app.
  #
  def current_app
    return @current_app if defined?(@current_app)
    if self.current_app_session
      @current_app = current_app_session.app
    else
      @current_app = nil
    end
  end

  # Makes sure an app is logged in.
  #
  # Note that it does not check whether the logged in app also is the
  # app specified in the url.
  #
  def require_login
    if self.current_app.nil?
      flash[:warning] = "You must be logged in to access this page"
#      redirect_to new_app_session_url
      return false
    end
  end 

  def page_name
    @page_name = self.auto_page_name
  end

  def auto_page_name
    return (params[:controller] + ' ' + params[:action]).gsub(/(^|\s)(.)/) {
        $1 + $2.upcase }
  end

  # Scrub sensitive parameters from your log
  # filter_parameter_logging :password
end

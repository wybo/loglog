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

class AppsController < ApplicationController
  ### Layout

  layout 'main'

  ### Filters

  before_filter :find, :page_name

  ### Filter-method

  def find_remote_user
    @remote_user = RemoteUser.find(params[:user_id], :params => {
        :perishable_token => params[:perishable_token]})
  end
  
  def find
    @app = App.find_by_name(params[:id])
  end

  ### REST-methods

  def index
    @apps = App.find(:all)
  end
end

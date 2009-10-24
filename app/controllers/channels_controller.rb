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

class ChannelsController < ApplicationController
  ### Layout

  layout 'main'

  ### Filters

  before_filter :find_app
  before_filter :find,
    :except => :index
  before_filter :page_name

  ### Bodies

  # see the BodyBuilder plugin.
  #
  # :head, :top and :sidebar are already set in application
#  body_parts :post
#
#  top_body :navigation_bar

  ### REST-methods

  def index
    @channels = @app.channels
  end

  def show
  end

  ### Filter-functions

  def find
    @channel = @app.channels.find_or_build_by_name(params[:id])
  end

  def page_name
    if params[:action] == "show"
      @page_name = "Channel " + @channel.name
    else
      super
    end
  end
end

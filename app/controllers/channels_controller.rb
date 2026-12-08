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

class ChannelsController < ApplicationController
  before_action :find_app
  before_action :find, only: :show

  def index
    @channels = @app.channels.order(:name)
  end

  def show; end

  private

    def find
      @channel = @app.channels.find_or_build_by_name(params[:id])
    end

    def page_name
      return super unless params[:action] == "show"

      @page_name = "Channel #{params[:id]}"
    end
end

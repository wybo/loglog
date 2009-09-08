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

class PeriodsController < ApplicationController
  ### Filters

  before_filter :find_app, :find_channel

  ### REST-methods

  def show
    @messages = @channel.messages.for_period(params[:id])
    respond_to do |format|
#      format.html do
#      end
      format.txt do
      end
    end
  end
end

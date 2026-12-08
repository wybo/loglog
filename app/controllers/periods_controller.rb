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

# Everything that was sent to a channel in the last day, week or month, as
# plain text, which LogiLogi mails to the users that subscribed to it.
class PeriodsController < ApplicationController
  before_action :find_app, :find_channel

  def show
    return head :not_found unless Message::PERIODS.key?(params[:id])

    @messages = @channel.messages.for_period(params[:id]).order(:created_at, :id)
    respond_to do |format|
      format.txt
    end
  end
end

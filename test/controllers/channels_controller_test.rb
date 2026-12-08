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

require "test_helper"

class ChannelsControllerTest < ActionController::TestCase
  def test_index
    get :index, params: { app_id: apps(:enll).name }
    assert_response :success
    assert_select "a[href=?]", "http://log.logilogi.org/apps/enll/channels/logis", text: "logis"
  end

  def test_show
    get :show, params: { app_id: apps(:enll).name, id: channels(:userjohnjohnson).name }
    assert_response :success
    assert_select "a[href=?] img[src=?]", "http://log.logilogi.org/apps/enll/channels/userjohnjohnson/feed.atom",
      "/images/rss.png"
    assert_select "a[href=?]", "http://log.logilogi.org/apps/enll/channels/userjohnjohnson/periods/weekly.txt",
      text: "[TXT]"
  end

  # Channels can be subscribed to before anything was sent to them
  def test_show_new_channel
    assert_no_difference -> { Channel.count } do
      get :show, params: { app_id: apps(:enll).name, id: "for_somebody" }
    end
    assert_response :success
    assert_select "h1", "Channel for_somebody"
  end

  def test_unknown_app
    assert_raises(ActiveRecord::RecordNotFound) do
      get :index, params: { app_id: "nope" }
    end
  end
end

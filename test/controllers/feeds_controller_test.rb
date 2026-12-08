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

class FeedsControllerTest < ActionController::TestCase
  def test_show
    get :show, params: { app_id: apps(:enll).name, channel_id: channels(:remarks).name }, format: "atom"
    assert_response :success
    assert_equal "application/atom+xml", @response.media_type

    feed = Nokogiri::XML(@response.body).remove_namespaces!
    assert_equal "LogLog Channel remarks", feed.at("feed > title").text
    entries = feed.css("entry")
    assert_equal channels(:remarks).messages.count, entries.size
    # newest first
    assert_equal "And thus and there and so Johns remark...", entries.first.at("content").text
    assert_equal "John Johnson", entries.first.at("author name").text
    assert_equal "http://www.logilogi.org/Mooo", entries.first.at("link")["href"]
    assert entries.first.at("updated")
  end

  def test_show_at_most_30
    channel = channels(:logis)
    35.times { channel.messages.create!(kind: "Logi", title: "Logi #{it}", text: "Text") }
    get :show, params: { app_id: "enll", channel_id: "logis" }, format: "atom"
    assert_equal 30, Nokogiri::XML(@response.body).remove_namespaces!.css("entry").size
  end

  def test_show_new_channel
    get :show, params: { app_id: "enll", channel_id: "by_nobody" }, format: "atom"
    assert_response :success
    assert_empty Nokogiri::XML(@response.body).remove_namespaces!.css("entry")
  end
end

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

class PeriodsControllerTest < ActionController::TestCase
  def test_show
    %w[daily weekly monthly].each do |period|
      get :show, params: { app_id: apps(:enll).name, channel_id: channels(:userjohnjohnson).name, id: period },
        format: "txt"
      assert_response :success
      assert_equal "text/plain", @response.media_type
    end
  end

  def test_show_contents
    get :show, params: { app_id: "enll", channel_id: "userjohnjohnson", id: "weekly" }, format: "txt"
    assert_includes @response.body, "~ Logi ~"
    assert_includes @response.body, "So it happened"
    assert_includes @response.body, "And thus and there and so Johns logi ..."
    assert_includes @response.body, "- John Johnson"
    assert_includes @response.body, "~ Remark ~"
    assert_includes @response.body, "Johns remark"
    # two weeks ago
    assert_not_includes @response.body, "Kevins remark"
  end

  # LogiLogi mails nothing when the periodical is empty
  def test_show_empty
    get :show, params: { app_id: "enll", channel_id: "nothing_here", id: "daily" }, format: "txt"
    assert_response :success
    assert_predicate @response.body.strip, :empty?
  end

  def test_wrong_period
    get :show, params: { app_id: "enll", channel_id: "logis", id: "yearly" }, format: "txt"
    assert_response :not_found
  end
end

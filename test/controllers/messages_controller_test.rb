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

class MessagesControllerTest < ActionController::TestCase
  # As LogiLogi sends them (with ActiveResource): JSON without a root
  LOGI = {
    kind: "Logi",
    channel_names: "logis,u_eduard_edison",
    title: "This is a logi",
    author: "Eduard Edison",
    text: "Hi, welcome to this logi",
    url: "http://www.yahoo.com"
  }.freeze

  def test_show
    login(:enll)
    get :show, params: { app_id: apps(:enll).name, id: messages(:logi_john_johnson_userjohnjohnson).id }, format: "xml"
    assert_response :success
    assert_equal "So it happened", Hash.from_xml(@response.body)["message"]["title"]

    get :show, params: { app_id: apps(:enll).name, id: messages(:logi_john_johnson_userjohnjohnson).id },
      format: "json"
    assert_equal "So it happened", @response.parsed_body["title"]
  end

  def test_show_only_messages_of_the_app
    assert_raises(ActiveRecord::RecordNotFound) do
      get :show, params: { app_id: apps(:frll).name, id: messages(:logi_john_johnson_userjohnjohnson).id },
        format: "json"
    end
  end

  def test_create
    enll = apps(:enll)
    logis = channels(:logis)

    # Not logged in, no message created
    assert_no_difference -> { Message.count } do
      post :create, params: { app_id: enll.name, message: LOGI }, format: "json"
    end
    assert_response :unauthorized

    # Logged in, a message created in each channel (and the new one created)
    login(enll)
    assert_difference -> { logis.messages.count } do
      assert_difference -> { Channel.count } do
        post :create, params: { app_id: enll.name, message: LOGI }, format: "json"
      end
    end
    assert_response :created
    assert_equal "This is a logi", enll.channels.find_by(name: "u_eduard_edison").messages.last.title
    assert_equal "This is a logi", @response.parsed_body["title"]
  end

  def test_create_as_active_resource_sends_it
    login(:enll)
    @request.headers["Content-Type"] = "application/json"
    assert_difference -> { channels(:logis).messages.count } do
      post :create, body: LOGI.merge(channel_names: "all,logis").to_json, params: { app_id: "enll" }, format: "json"
    end
    assert_response :created
    assert_equal "This is a logi", channels(:logis).messages.latest.first.title
    assert_equal "all at enll", apps(:enll).channels.find_by(name: "all").title
  end

  def test_create_in_one_channel
    login(:enll)
    assert_difference -> { channels(:remarks).messages.count } do
      post :create, params: { app_id: "enll",
                              message: LOGI.except(:channel_names).merge(kind: "Remark",
                                channel_name: "remarks") }, format: "xml"
    end
    assert_response :created
    assert_equal "Remark", Hash.from_xml(@response.body)["message"]["kind"]
  end

  def test_create_without_channel
    login(:enll)
    assert_no_difference -> { Message.count } do
      post :create, params: { app_id: "enll", message: LOGI.except(:channel_names) }, format: "json"
    end
    assert_response :unprocessable_content
  end

  def test_create_invalid
    login(:enll)
    assert_no_difference -> { Message.count } do
      post :create, params: { app_id: "enll", message: LOGI.merge(text: "") }, format: "json"
    end
    assert_response :unprocessable_content
    assert_equal [ "Text can't be blank" ], @response.parsed_body["errors"]
  end

  def test_create_for_another_app
    login(:frll)
    assert_no_difference -> { Message.count } do
      post :create, params: { app_id: "enll", message: LOGI }, format: "json"
    end
    assert_response :forbidden
  end

  def test_create_with_wrong_api_key
    @request.headers["Authorization"] = ActionController::HttpAuthentication::Basic.encode_credentials("wrong", "")
    post :create, params: { app_id: "enll", message: LOGI }, format: "json"
    assert_response :unauthorized
  end

  def test_create_non_unique
    login(:enll)

    # Non-unique message, not created again, but that's fine
    m1 = messages(:logi_unique_logis)
    assert_no_difference -> { channels(:logis).messages.count } do
      post :create, params: { app_id: "enll", message: LOGI.merge(channel_names: "logis",
        unique_id: m1.unique_id) }, format: "json"
    end
    assert_response :created
  end
end

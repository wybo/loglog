#--#
# Copyright: (c) 2009 The LogiLogi Foundation <foundation@logilogi.org>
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

require File.dirname(__FILE__) + '/../test_helper'
require 'messages_controller'

class MessagesControllerTest < ActionController::TestCase
  fixtures :all

  def setup
    @controller = MessagesController.new
    setup_request
  end

  ### Actions

  # REST-methods

  def test_show
    get :show, :app_id => apps(:enll).name,
        :id => messages(:logi_john_johnson_userjohnjohnson).id,
        :format => "xml"
    assert_response :success
  end

  def test_create
    enll = apps(:enll)
    logis = channels(:logis)
    messages_count = logis.messages.count

    # Not logged in, no message created
    post :create, :app_id => enll.name, :format => "xml",
        :message => {
            :kind => "Logi",
            :channel_names => logis.name.to_s + ",u_eduard_edison",
            :title => "This is a logi",
            :author => "Eduard Edison",
            :text => "Hi, welcome to this logi",
            :url => "http://www.yahoo.com"}
    logis.reload
    assert_equal messages_count, logis.messages.count

    # Logged in, a message created
    login(enll)
    post :create, :app_id => enll.name, :format => "xml",
        :message => {
            :kind => "Logi",
            :channel_names => logis.name.to_s + ",u_eduard_edison",
            :title => "This is a second logi",
            :author => "Eduard Edison",
            :text => "Hi, welcome to another logi",
            :url => "http://www.yahoo.com"}
    logis.reload
    assert_equal messages_count + 1, logis.messages.count
  end

  def test_create_non_unique
    enll = apps(:enll)
    logis = channels(:logis)
    messages_count = logis.messages.count
    login(enll)

    # Non-unique message, not created
    m1 = messages(:logi_unique_logis)
    post :create, :app_id => enll.name, :format => "xml",
        :message => {
            :kind => "Logi",
            :channel_names => logis.name.to_s + ",u_eduard_edison",
            :title => "This is a second logi",
            :author => "Eduard Edison",
            :text => "Hi, welcome to another logi",
            :url => "http://www.yahoo.com",
            :unique_id => m1.unique_id}
    logis.reload
    assert_equal messages_count, logis.messages.count
  end
end

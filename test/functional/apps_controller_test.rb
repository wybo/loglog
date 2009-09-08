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
require 'channels_controller'

class AppsControllerTest < ActionController::TestCase
  fixtures :all

  def setup
    @controller = AppsController.new
    setup_request
  end

  ### Actions

  # REST-methods

  def test_index
    get :index, :id => apps(:enll).name
    assert_response :success
  end
end

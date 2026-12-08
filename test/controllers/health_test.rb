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

class HealthTest < ActionDispatch::IntegrationTest
  def test_up
    get "/up"
    assert_response :success
  end

  def test_root
    get "/"
    assert_response :success
    assert_select "link[href=?]", "/stylesheets/loglog.css"
  end
end

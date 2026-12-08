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

class AppTest < ActiveSupport::TestCase
  def test_channels_find_or_build_by_name
    a = apps(:enll)
    # existing
    assert_equal channels(:logis), a.channels.find_or_build_by_name("logis")

    # new
    channel = a.channels.find_or_build_by_name("far_cries")
    assert_equal "far_cries", channel.name
    assert_predicate channel, :new_record?
    assert_equal a, channel.app
  end

  def test_api_key_is_generated
    a = App.create!(name: "esll", email: "wybo@logilogi.org")
    assert_equal 24, a.api_key.length
    assert_equal a, App.authenticate(a.api_key)
  end

  def test_authenticate
    assert_equal apps(:enll), App.authenticate("prBFU_oAhoG5eu6zlY2O")
    assert_nil App.authenticate("wrong")
    assert_nil App.authenticate("")
    assert_nil App.authenticate(nil)
  end

  def test_validations
    assert_not App.new(name: "with space", email: "a@b.org").valid?
    assert_not App.new(name: "enll", email: "a@b.org").valid?
    assert_not App.new(name: "nlll", email: "not an address").valid?
    assert App.new(name: "nl_ll", email: "a.b+c@d.org").valid?
  end

  def test_to_param
    assert_equal "enll", apps(:enll).to_param
  end
end

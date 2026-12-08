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

class ChannelTest < ActiveSupport::TestCase
  def test_for_period
    # daily
    assert_includes channels(:userjohnjohnson).messages.for_period("daily"),
      messages(:logi_john_johnson_userjohnjohnson)
    assert_not_includes channels(:userjohnjohnson).messages.for_period("daily"),
      messages(:remark_john_johnson_userjohnjohnson)

    # weekly
    assert_includes channels(:remarks).messages.for_period("weekly"), messages(:remark_john_johnson_remarks)
    assert_not_includes channels(:remarks).messages.for_period("weekly"), messages(:remark_kevin_kohl_remarks)

    # monthly
    assert_includes channels(:remarks).messages.for_period("monthly"), messages(:remark_kevin_kohl_remarks)
    assert_not_includes channels(:remarks).messages.for_period("monthly"), messages(:remark_sander_samson_remarks)
  end

  def test_for_wrong_period
    assert_raises(ArgumentError) { Message.for_period("yearly") }
  end

  def test_assert_title
    c = Channel.new(name: "babbe", app: apps(:enll))
    assert_nil c.title
    c.save!
    assert_equal "babbe at enll", c.title
  end

  def test_names_are_unique_per_app
    assert_not Channel.new(name: "logis", app: apps(:enll)).valid?
    assert Channel.new(name: "logis", app: apps(:frll)).valid?
  end
end

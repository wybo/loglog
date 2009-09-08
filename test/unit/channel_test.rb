#--#
# Copyright: (c) 2009 The LogiLogi Foundation <foundation@logilogi.org>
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

require File.dirname(__FILE__) + '/../test_helper'

class ChannelTest < ActiveSupport::TestCase
  fixtures :all

  def test_for_period
    # daily
    assert channels(:userjohnjohnson).messages.for_period("daily").include?(
        messages(:logi_john_johnson_userjohnjohnson))
    assert !channels(:userjohnjohnson).messages.for_period("daily").include?(
        messages(:remark_john_johnson_userjohnjohnson))

    # weekly
    assert channels(:remarks).messages.for_period("weekly").include?(
        messages(:remark_john_johnson_remarks))
    assert !channels(:remarks).messages.for_period("weekly").include?(
        messages(:remark_kevin_kohl_remarks))

    # monthly
    assert channels(:remarks).messages.for_period("monthly").include?(
        messages(:remark_kevin_kohl_remarks))
    assert !channels(:remarks).messages.for_period("monthly").include?(
        messages(:remark_sander_samson_remarks))
  end

  def test_assert_title
    c = Channel.new(:name => 'babbe', :app => apps(:enll))
    assert c.title.nil?
    c.save
    assert c.title
  end
end

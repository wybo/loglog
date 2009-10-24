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

class MessageTest < ActiveSupport::TestCase
  fixtures :all

  # Saving

  def test_validations_uniqueness
    m1 = messages(:logi_unique_logis)
    m2 = Message.new(:channel_id => m1.channel_id,
        :text => 'Muha',
        :unique_id => m1.unique_id)
    assert !m2.save
  end

  # Methods

  def test_set_channel_from
    # set
    m = messages(:logi_john_johnson_logis)
    m.set_channel_from(apps(:enll), 'remarks')
    assert_equal channels(:remarks), m.channel
  end

  def test_not_unique
    m1 = messages(:logi_unique_logis)
    m2 = Message.new(:channel_id => m1.channel_id, 
        :text => 'Muha',
        :unique_id => m1.unique_id)
    assert m2.not_unique?
  end
end

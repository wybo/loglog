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

class MessageTest < ActiveSupport::TestCase
  # Saving

  def test_validations_uniqueness
    m1 = messages(:logi_unique_logis)
    m2 = Message.new(channel_id: m1.channel_id, text: "Muha", unique_id: m1.unique_id)
    assert_not m2.save

    # in another channel it is fine
    m3 = Message.new(channel: channels(:remarks), text: "Muha", unique_id: m1.unique_id)
    assert m3.save
  end

  def test_text_is_required
    assert_not Message.new(channel: channels(:logis), text: "").valid?
  end

  def test_long_texts_are_cut_off
    m = Message.create!(channel: channels(:logis), title: "T" * 100, text: "x" * 500,
      url: "https://en.logilogi.org/#{"y" * 200}")
    assert_equal 80, m.title.length
    assert_equal 300, m.text.length
    # but urls stay whole
    assert_equal 224, m.url.length
  end

  # Methods

  def test_set_channel_from
    m = messages(:logi_john_johnson_logis)
    m.set_channel_from(apps(:enll), "remarks")
    assert_equal channels(:remarks), m.channel
  end

  def test_set_channel_from_creates_the_channel
    m = Message.new(text: "New")
    m.set_channel_from(apps(:enll), "for_eduard_edison")
    assert_difference -> { Channel.count } do
      m.save!
    end
    assert_equal "for_eduard_edison at enll", m.channel.title
  end

  def test_not_unique
    m1 = messages(:logi_unique_logis)
    m2 = Message.new(channel_id: m1.channel_id, text: "Muha", unique_id: m1.unique_id)
    assert_predicate m2, :not_unique?
    assert_not m1.not_unique?
    assert_not Message.new(channel_id: m1.channel_id, text: "Muha").not_unique?
  end
end

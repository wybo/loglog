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

# Something that happened in an app, sent to one of its channels.
class Message < ApplicationRecord
  ### Constants

  PERIODS = {
    "daily" => 1.day,
    "weekly" => 1.week,
    "monthly" => 1.month
  }.freeze

  # Longer texts are cut off (MySQL used to do that by itself)
  SHORTENED_ATTRIBUTES = %w[kind title author text].freeze

  ### Relationships

  belongs_to :channel

  ### Scopes

  # The messages of the last day, week or month (with ten minutes of slack, for
  # periodicals that are fetched at the same time every day)
  scope :for_period, lambda { |period|
    length = PERIODS.fetch(period.to_s) { raise ArgumentError, "Wrong period given: #{period}" }
    where(created_at: (length - 10.minutes).ago..)
  }
  scope :latest, -> { order(created_at: :desc, id: :desc) }

  ### Filters

  before_validation :shorten_attributes

  ### Validations

  validates :text, presence: true
  validates :unique_id, uniqueness: { scope: :channel_id }, allow_nil: true

  ### Methods

  # For finding out if this is a duplicate (of a message sent before to the
  # same channel)
  def not_unique?
    unique_id.present? && Message.where(channel:, unique_id:).where.not(id:).exists?
  end

  # Sets the channel with the given name of the app, which is created if it
  # doesn't exist yet.
  def set_channel_from(app, channel_name)
    self.channel = app.channels.find_or_build_by_name(channel_name)
  end

  private

    def shorten_attributes
      SHORTENED_ATTRIBUTES.each do |attribute|
        limit = self.class.columns_hash[attribute].limit
        value = self[attribute]
        self[attribute] = value.truncate(limit, omission: "") if value && value.length > limit
      end
    end
end

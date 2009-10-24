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

class Message < ActiveRecord::Base
  ### Relationships

  belongs_to :channel

  ### Named scopes

  named_scope :for_period, lambda { |period|
      { :conditions =>
          case period
          when "daily"
            'created_at > "' + (1.day - 10.minutes).ago.to_s(:db) + '"'
          when "weekly"
            'created_at > "' + (1.week - 10.minutes).ago.to_s(:db) + '"'
          when "monthly"
            'created_at > "' + (1.month - 10.minutes).ago.to_s(:db) + '"'
          else
            raise 'Wrong period given'
          end }
  }

  ###### Validations

  validates_uniqueness_of :unique_id, :scope => :channel_id, :allow_nil => :true

  ### Methods

  # For finding out if this is a duplicate
  #
  def not_unique?
    Message.find_by_unique_id(self.unique_id)
  end

  # Gets a channel for the given name & app
  #
  def set_channel_from(app, channel_name)
    self.channel = app.channels.find_or_build_by_name(channel_name)
  end
end

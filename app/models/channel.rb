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

# Where messages are sent to, like "logis" or "by_john_johnson". Each channel
# can be read as an Atom feed and as daily, weekly and monthly periodicals.
class Channel < ApplicationRecord
  ### Relationships

  belongs_to :app
  has_many :messages, dependent: :delete_all

  ### Filters

  before_validation :assert_title

  ### Validations

  validates :name, presence: true, length: { maximum: 40 }, uniqueness: { scope: :app_id }

  ### Methods

  def to_param
    name
  end

  private

    def assert_title
      self.title = "#{name} at #{app&.name}" if title.blank?
    end
end

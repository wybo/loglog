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

# An application (like a language of LogiLogi) that sends its messages to
# LogLog. It authenticates with its API key, the single_access_token.
class App < ApplicationRecord
  ### Constants

  EMAIL_FORMAT = /\A[A-Za-z0-9_.\-+]+@[A-Za-z0-9._-]+\.[A-Za-z]+\z/

  ### Relationships

  has_many :channels, dependent: :destroy do
    # The channel with the given name, or a new (unsaved) one: channels are
    # created when the first message is sent to them.
    def find_or_build_by_name(name)
      find_by(name:) || build(name:)
    end
  end

  ### Tokens

  has_secure_token :single_access_token
  alias_attribute :api_key, :single_access_token

  ### Validations

  validates :name, uniqueness: true, length: { maximum: 20 },
    format: { with: /\A\w+\z/, message: "should only contain alphanumerical symbols or underscores" }
  validates :email, uniqueness: true, length: { maximum: 40 },
    format: { with: EMAIL_FORMAT, message: "is incorrect, please check for typo's" }

  ### Class-methods

  # The app with the given API key, if there is one.
  def self.authenticate(api_key)
    return if api_key.blank?

    find_by(single_access_token: api_key.to_s)
  end

  ### Methods

  def to_param
    name
  end
end

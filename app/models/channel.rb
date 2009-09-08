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

class Channel < ActiveRecord::Base
  ### Relationships

  belongs_to :app
  has_many :messages, :dependent => :destroy
  has_many :subscriptions, :dependent => :destroy
  has_many :users, :through => :subscriptions

  ### Filters

  before_create :assert_title

  ### Filter-methods

  def assert_title
    if self.title.nil? or self.title.empty?
      self.title = self.name + " at " + self.app.name
    end
  end
end

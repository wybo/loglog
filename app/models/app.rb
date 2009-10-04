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

class App < ActiveRecord::Base
  ### Acts as
  
  acts_as_authentic do |options| 
    options.login_field = :email
  end

  ### Relationships

  has_many :channels, :dependent => :destroy do
      def find_or_build_by_name(name)
        channel = find_by_name(name)
        if channel
          return channel
        else
          return Channel.new(:app => proxy_owner, :name => name)
        end
      end
    end

  ### Filters
  
  before_create :assert_persistence_token

  ### Validations

  validates_uniqueness_of :name
  validates_format_of :name, :with => /^[\w_]+$/,
                      :message => "should only contain alphanumerical symbols or" +
                          " underscores"
  validates_uniqueness_of :email
  validates_format_of :email, :with => /^[A-Za-z0-9_\.\-]+@[A-Za-z0-9\._-]+\.[A-Za-z]+$/,
                      :message => "is incorrect, please check for typo's"
  validates_length_of :password, :minimum => 6, :on => :create, :allow_nil => true

  ### Filter-functions (some are public)

  protected

  # Makes sure the persistence token is not null.
  #
  def assert_persistence_token
    if self.persistence_token.nil? or self.persistence_token.empty?
      self.persistence_token = App.unique_token
    end
  end
end

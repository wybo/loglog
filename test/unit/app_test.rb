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

class AppTest < ActiveSupport::TestCase
  fixtures :all

  def test_channels_find_or_build_by_name
    a = apps(:enll)
    # existing
    assert_equal channels(:logis),
        a.channels.find_or_build_by_name('logis')

    # new
    assert_equal 'far_cries',
        a.channels.find_or_build_by_name('far_cries').name
  end

  def test_assert_persistence_token
    a = App.new(:name => "frll", :email => "wybo@logilo.org",
        :password => "burp123",
        :password_confirmation => "burp123")
    assert a.save
    a.reload
    assert a.persistence_token
    assert !a.persistence_token.empty?
  end
end

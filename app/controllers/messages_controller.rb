#--#
# Copyright: (c) 2006-2009 The LogiLogi Foundation <foundation@logilogi.org>
#
# License:
#   This file is part of the LogLog program. LogiLogi is Free Software.
#   You can run/distribute/modify LogLog under the terms of the GNU Affero
#   General Public License version 3. The Affero GPL states that running a
#   modified version or a derivative work also requires you to make the source
#   code of that work available to everyone that can interact with it. We
#   chose the Affero GPL to ensure that LogLog remains open and libre
#   (doc/LICENSE contains the full text of the legally binding license).
#++#

class MessagesController < ApplicationController
  ### Filters

  before_filter :find_app
  before_filter :find, :only => :show

  ### Filter-functions

  def find
    @message = Message.find(params[:id])
  end

  ### REST-methods

  def show
    respond_to do |format|
      format.xml { render :xml => @message }
    end
  end

  def create
    if current_app == @app
      m_params = params[:message].dup
      ok, last_message = true
      if m_params[:channel_names]
        m_params.delete(:channel_names).split(',').each do |channel_name|
          ok = self.save_message(m_params, @app, channel_name) if ok
        end
      elsif m_params[:channel_name]
        channel_name = m_params.delete(:channel_name)
        ok = self.save_message(m_params, @app, channel_name)
      end
  
      if ok
        render :xml => last_message, :status => :created,
            :location => last_message
      else
        render :xml => last_message.errors, :status => :unprocessable_entity
      end
    else
      render :xml => {:error => "You have no permission to do this"},
          :status => :unprocessable_entity
    end
  end

  ### Helpers

  def save_message(mess, app, channel_name)
    last_message = Message.new(mess)
    last_message.set_channel_from(app, channel_name)
    ok = last_message.save
    if ok or last_message.not_unique?
      return true
    else
      return false
    end
  end
end

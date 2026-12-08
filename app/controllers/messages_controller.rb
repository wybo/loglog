#--#
# Copyright: (c) 2006-2026 The LogiLogi Foundation <foundation@logilogi.org>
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

# Apps send their messages here (with ActiveResource), with their API key. A
# message is saved once for each of the channels it is sent to; the channels
# are created when needed.
class MessagesController < ApplicationController
  # Apps send their API key instead
  skip_forgery_protection

  # ActiveResource sends the attributes without the "message" root
  wrap_parameters :message, include: %w[kind title author text url unique_id channel_name channel_names],
    format: %i[json xml url_encoded_form]

  before_action :find_app
  before_action :require_app, only: :create

  def show
    @message = Message.joins(:channel).where(channels: { app_id: @app.id }).find(params.expect(:id))
    respond_to do |format|
      format.json { render json: @message }
      format.xml { render xml: @message }
    end
  end

  def create
    attributes = message_params
    channel_names = channel_names_from(attributes)
    return render_error("No channel given", :unprocessable_content) if channel_names.empty?

    messages = channel_names.map { save_message(attributes, it) }
    failed = messages.find { it.new_record? && !it.not_unique? }
    return render_error(failed.errors.full_messages.to_sentence, :unprocessable_content) if failed

    message = messages.reject(&:new_record?).last || messages.last
    respond_to do |format|
      format.json { render json: message, status: :created }
      format.xml { render xml: message, status: :created }
    end
  end

  private

    def require_app
      return if current_app && current_app == @app

      request_http_basic_authentication("LogLog") unless current_app
      render_error("You have no permission to do this", :forbidden) if current_app
    end

    def message_params
      params.expect(message: %i[kind title author text url unique_id channel_name channel_names])
    end

    def channel_names_from(attributes)
      names = attributes.delete(:channel_names).to_s.split(",")
      names << attributes.delete(:channel_name).to_s
      names.map(&:strip).compact_blank.uniq
    end

    def save_message(attributes, channel_name)
      message = Message.new(attributes)
      message.set_channel_from(@app, channel_name)
      Message.transaction { message.save }
      message
    rescue ActiveRecord::RecordNotUnique
      message
    end

    def render_error(text, status)
      respond_to do |format|
        format.json { render json: { errors: [ text ] }, status: }
        format.xml { render xml: { errors: [ text ] }, status: }
        format.any { head status }
      end
    end
end

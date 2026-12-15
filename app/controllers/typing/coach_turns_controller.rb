# frozen_string_literal: true

module Typing
  class CoachTurnsController < ApplicationController
    def create
      @problem = ProblemFixture.default
      stack = LocalStack.build
      result = CoachTurn.call(
        buffer: params.require(:buffer), selection: params[:selection], cursor: params[:cursor],
        message: params[:message].to_s, lease_session: stack.lease_session,
        chat_client: stack.chat_client, problem: @problem
      )
      @buffer, @message = params[:buffer], params[:message]
      if result.status == :busy
        @busy_signal = result.busy_signal
        render "typing/sessions/show", status: :service_unavailable
      else
        @coach_text = result.coach_text
        render "typing/sessions/show"
      end
    rescue CoachTurn::MissingBufferError
      redirect_to typing_session_path, alert: "Live editor buffer is required on every coach turn."
    rescue Ai::Configuration::HostedLlmError, Ai::Lease::ConfigurationError => e
      redirect_to typing_session_path, alert: "Local coach unavailable: #{e.message}"
    end
  end
end

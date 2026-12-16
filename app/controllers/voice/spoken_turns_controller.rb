# frozen_string_literal: true

module Voice
  class SpokenTurnsController < ApplicationController
    def create
      @problem = Typing::ProblemFixture.default
      stack = Typing::LocalStack.build
      pcm = extract_pcm(params[:pcm])
      session[:voice_opened_at] ||= Time.current.iso8601(6)
      result = SpokenTurn.call(
        user: Current.user, buffer: params.require(:buffer),
        selection: params[:selection], cursor: params[:cursor],
        learner_text: params[:learner_text].presence, pcm:,
        lease_session: stack.lease_session, chat_client: stack.chat_client,
        stt: Stt.build, tts: KokoroTts.build, problem: @problem
      )
      @buffer = params[:buffer]
      @learner_text = result.learner_text
      @tts_chunks = result.tts_chunks
      @transcript_turns = Current.user.practice_attempts
        .where(created_at: Time.zone.parse(session[:voice_opened_at])..)
        .order(:id)
      if result.status == :busy
        @busy_signal = result.busy_signal
        render "voice/sessions/show", status: :service_unavailable
      else
        @coach_text = result.coach_text
        @coach_speaking = true
        render "voice/sessions/show"
      end
    rescue SpokenTurn::MissingBufferError
      redirect_to voice_session_path, alert: "Live editor buffer is required on every spoken coach turn."
    rescue SpokenTurn::MissingTranscriptError
      redirect_to voice_session_path, alert: "Spoken turn needs microphone audio (or a transcript). Allow the mic, then hold Speak and release to send."
    rescue Stt::ConfigurationError, Stt::Http::Error => e
      redirect_to voice_session_path, alert: "Voice STT misconfigured: #{e.message}"
    rescue KokoroTts::ConfigurationError, KokoroTts::EngineError => e
      redirect_to voice_session_path, alert: "Voice TTS misconfigured: #{e.message}"
    rescue Ai::Configuration::HostedLlmError, Ai::Lease::ConfigurationError => e
      redirect_to voice_session_path, alert: "Local coach unavailable: #{e.message}"
    end

    private

    def extract_pcm(value)
      return if value.blank?
      return value.read if value.respond_to?(:read)

      value.to_s.b
    end
  end
end

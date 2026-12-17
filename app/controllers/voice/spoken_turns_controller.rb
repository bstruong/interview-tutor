# frozen_string_literal: true

require "net/http"

module Voice
  class SpokenTurnsController < ApplicationController
    # Network failures must not echo hostnames into flash (public-repo hygiene).
    # Qualify ::Net — under module Voice, bare Net resolves as Voice::…::Net.
    UPSTREAM_NETWORK = [
      Errno::ECONNREFUSED, Errno::EHOSTUNREACH, Errno::ETIMEDOUT,
      ::Net::OpenTimeout, ::Net::ReadTimeout, SocketError
    ].freeze

    def create
      @problem = Typing::ProblemFixture.default
      stack = Typing::LocalStack.build
      pcm = extract_pcm(params[:pcm])
      @practice_session = ensure_practice_session!
      result = SpokenTurn.call(
        user: Current.user, buffer: params.require(:buffer),
        selection: params[:selection], cursor: params[:cursor],
        learner_text: params[:learner_text].presence, pcm:,
        lease_session: stack.lease_session, chat_client: stack.chat_client,
        stt: Stt.build, tts: KokoroTts.build, problem: @problem,
        practice_session: @practice_session
      )
      @buffer = params[:buffer]
      @learner_text = result.learner_text
      @tts_chunks = result.tts_chunks
      load_transcript_turns!
      if result.status == :busy
        @busy_signal = result.busy_signal
        render "voice/sessions/show", status: :service_unavailable
      else
        @coach_text = result.coach_text
        @coach_speaking = true
        render "voice/sessions/show"
      end
    rescue SpokenTurn::MissingBufferError
      fail_turn! "Live editor buffer is required on every spoken coach turn."
    rescue SpokenTurn::MissingTranscriptError
      fail_turn! "Spoken turn needs microphone audio (or a transcript). Allow the mic, then hold Speak and release to send."
    rescue SpokenTurn::MaxTokensError => e
      fail_turn! "Local coach max_tokens too low: #{e.message}"
    rescue Stt::ConfigurationError, Stt::Http::Error => e
      fail_turn! "Voice STT misconfigured: #{e.message}"
    rescue KokoroTts::ConfigurationError, KokoroTts::EngineError => e
      fail_turn! "Voice TTS misconfigured: #{e.message}"
    rescue Ai::Configuration::HostedLlmError, Ai::Lease::ConfigurationError => e
      fail_turn! "Local coach unavailable: #{e.message}"
    rescue Ai::ChatClient::EmptyContentError => e
      fail_turn! "Local coach returned no visible content: #{e.message}"
    rescue *UPSTREAM_NETWORK
      fail_turn! "Voice upstream unreachable. Check <stt-endpoint> / <llm-endpoint>, then hold Speak again."
    rescue RuntimeError => e
      raise unless e.message.match?(/\ALLM HTTP \d+\z/)
      fail_turn! "Local coach HTTP error: #{e.message}. Check <llm-endpoint>."
    end

    private

    def extract_pcm(value)
      return if value.blank?
      return value.read if value.respond_to?(:read)

      value.to_s.b
    end

    def ensure_practice_session!
      id = session[:practice_session_id]
      ps = Current.user.practice_sessions.find_by(id:) if id
      ps ||= Practice::VoiceSession.start(user: Current.user, problem: @problem)
      session[:practice_session_id] = ps.id
      ps
    end

    def load_transcript_turns!
      @transcript_turns = (@practice_session || ensure_practice_session!).practice_attempts.order(:id)
    end

    # Render (not redirect) so voice-mic fetch can swap flash into the panel.
    def fail_turn!(message)
      flash.now[:alert] = message
      @problem ||= Typing::ProblemFixture.default
      @buffer = params[:buffer]
      @practice_session = ensure_practice_session!
      load_transcript_turns!
      render "voice/sessions/show", status: :unprocessable_entity
    end
  end
end

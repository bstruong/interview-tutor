# frozen_string_literal: true

module Voice
  # One spoken coach turn: STT/stub → PII scrub → lease/LLM with live buffer → persist text, discard PCM.
  class SpokenTurn
    class MissingBufferError < StandardError; end
    class MissingTranscriptError < StandardError; end
    class MaxTokensError < StandardError; end

    Result = Data.define(:status, :learner_text, :coach_text, :busy_signal, :messages, :attempt, :tts_chunks)

    SYSTEM = <<~TEXT.squish
      You are F.R.I.D.A.Y., Interview Tutor's voice coach. Speak concise
      feedback, hints, advice, and explanations on the learner's live editor
      buffer. The buffer is labeled with 1-based editor line numbers matching
      what the learner sees — cite them (e.g. "line 3") and short snippets when
      referring to code. Prefer fenced ruby blocks for multi-line suggestions
      (put a newline after the language tag, e.g. ```ruby then code). Do not
      claim you executed the code. Original coaching only.
    TEXT

    def self.call(**) = new(**).call

    def initialize(user:, buffer:, lease_session:, chat_client:, stt:,
                   learner_text: nil, pcm: nil, selection: nil, cursor: nil,
                   tts: nil, problem: Typing::ProblemFixture.default, practice_session: nil)
      @user, @buffer, @lease_session, @chat_client = user, buffer.to_s, lease_session, chat_client
      @learner_text, @pcm, @selection, @cursor = learner_text, pcm, selection.presence, cursor
      @stt, @tts, @problem, @practice_session = stt, tts, problem, practice_session
    end

    def call
      raise MissingBufferError, "live editor buffer required on every spoken coach turn" if @buffer.blank?
      tokens = @chat_client.max_tokens
      raise MaxTokensError, "max_tokens must be >= 512 (got #{tokens})" if tokens.to_i < 512

      raw = resolve_transcript!
      scrubbed = PiiScrub.call(raw).text
      raise MissingTranscriptError, "spoken transcript required" if scrubbed.blank?

      messages = build_messages(scrubbed)
      turn = Ai::ChatTurn.new(lease_session: @lease_session, chat_client: @chat_client)
      coach = turn.run!(messages:)
      chunks = @tts ? @tts.synthesize(coach) : []
      attempt = Practice::RecordAttempt.call(
        user: @user, learner_text: scrubbed, coach_text: coach, pcm: @pcm,
        practice_session: @practice_session
      )
      Result.new(status: :ok, learner_text: scrubbed, coach_text: coach, busy_signal: nil,
                 messages:, attempt:, tts_chunks: chunks)
    rescue Ai::Lease::BusyError, Ai::Lease::ForeignHolderError => e
      Result.new(status: :busy, learner_text: scrubbed, coach_text: nil,
                 busy_signal: Ai::BusyLeaseSignal.from_error(e), messages:, attempt: nil, tts_chunks: [])
    end

    private

    def resolve_transcript!
      return @learner_text.to_s if @learner_text.present?
      raise MissingTranscriptError, "spoken transcript or pcm required" if @pcm.nil?
      @stt.transcribe(@pcm)
    end

    def build_messages(scrubbed)
      context = Typing::EditorContext.block(buffer: @buffer, selection: @selection, cursor: @cursor)
      user = +"# #{@problem.title}\n#{@problem.statement}\n\n#{context}\n\nLearner (spoken): #{scrubbed}"
      [ { role: "system", content: SYSTEM }, { role: "user", content: user } ]
    end
  end
end

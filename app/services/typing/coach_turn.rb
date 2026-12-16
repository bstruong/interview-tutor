# frozen_string_literal: true

module Typing
  # One typing coach turn via Bet B lease/LLM. Live editor buffer is mandatory.
  class CoachTurn
    class MissingBufferError < StandardError; end
    class MaxTokensError < StandardError; end

    Result = Data.define(:status, :coach_text, :busy_signal, :messages)

    SYSTEM = <<~TEXT.squish
      You are Interview Tutor's typing coach. Give concise feedback, hints,
      advice, and explanations on the learner's live editor buffer. The buffer
      is labeled with 1-based editor line numbers matching what the learner
      sees — cite them (e.g. "line 3") and short snippets when referring to
      code. Prefer fenced ruby blocks for multi-line suggestions (newline after
      the language tag, e.g. ```ruby then code). Do not claim you executed the
      code. Original coaching only.
    TEXT

    def self.call(**) = new(**).call

    def initialize(buffer:, message:, selection: nil, cursor: nil,
                   lease_session:, chat_client:, problem: ProblemFixture.default)
      @buffer, @message = buffer.to_s, message.to_s
      @selection, @cursor = selection.presence, cursor
      @lease_session, @chat_client, @problem = lease_session, chat_client, problem
    end

    def call
      raise MissingBufferError, "live editor buffer required on every coach turn" if @buffer.blank?
      tokens = @chat_client.max_tokens
      raise MaxTokensError, "max_tokens must be >= 512 (got #{tokens})" if tokens.to_i < 512

      messages = build_messages
      turn = Ai::ChatTurn.new(lease_session: @lease_session, chat_client: @chat_client)
      text = turn.run!(messages:)
      Result.new(status: :ok, coach_text: text, busy_signal: nil, messages:)
    rescue Ai::Lease::BusyError, Ai::Lease::ForeignHolderError => e
      Result.new(status: :busy, coach_text: nil, busy_signal: Ai::BusyLeaseSignal.from_error(e), messages:)
    end

    private

    def build_messages
      context = EditorContext.block(buffer: @buffer, selection: @selection, cursor: @cursor)
      user = +"# #{@problem.title}\n#{@problem.statement}\n\n#{context}"
      user << "\n\nLearner: #{@message}" if @message.present?

      [
        { role: "system", content: SYSTEM },
        { role: "user", content: user }
      ]
    end
  end
end

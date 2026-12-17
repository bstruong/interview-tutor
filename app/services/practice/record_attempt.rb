# frozen_string_literal: true

module Practice
  # Public write API: persist scrubbed text turn; discard raw PCM (never store).
  class RecordAttempt
    def self.call(user:, learner_text:, coach_text:, pcm: nil, practice_session: nil)
      new(user:, learner_text:, coach_text:, pcm:, practice_session:).call
    end

    def initialize(user:, learner_text:, coach_text:, pcm: nil, practice_session: nil)
      @user, @learner_text, @coach_text, @pcm = user, learner_text, coach_text, pcm
      @practice_session = practice_session
    end

    def call
      discard_pcm!
      @user.practice_attempts.create!(
        learner_text: @learner_text, coach_text: @coach_text, practice_session: @practice_session
      )
    end

    private

    def discard_pcm!
      # Intentional: accept PCM for the call path, then drop it. No column, no blob.
      @pcm = nil
    end
  end
end

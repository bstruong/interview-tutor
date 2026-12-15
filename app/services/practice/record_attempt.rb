# frozen_string_literal: true

module Practice
  # Public write API: persist scrubbed text turn; discard raw PCM (never store).
  class RecordAttempt
    def self.call(user:, learner_text:, coach_text:, pcm: nil)
      new(user:, learner_text:, coach_text:, pcm:).call
    end

    def initialize(user:, learner_text:, coach_text:, pcm: nil)
      @user, @learner_text, @coach_text, @pcm = user, learner_text, coach_text, pcm
    end

    def call
      discard_pcm!
      @user.practice_attempts.create!(learner_text: @learner_text, coach_text: @coach_text)
    end

    private

    def discard_pcm!
      # Intentional: accept PCM for the call path, then drop it. No column, no blob.
      @pcm = nil
    end
  end
end

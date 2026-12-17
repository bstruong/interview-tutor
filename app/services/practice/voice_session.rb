# frozen_string_literal: true

module Practice
  # Open a visit; finish once with final CodeMirror text (never audio).
  class VoiceSession
    def self.start(user:, problem:)
      user.practice_sessions.create!(
        problem_title: problem.title, problem_slug: problem.slug, started_at: Time.current
      )
    end

    def self.finish(session:, buffer:)
      return session if session.finished?

      session.update!(final_buffer: buffer.to_s, finished_at: Time.current)
      session
    end
  end
end

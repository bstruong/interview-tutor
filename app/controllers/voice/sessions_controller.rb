# frozen_string_literal: true

module Voice
  class SessionsController < ApplicationController
    def show
      @problem = Typing::ProblemFixture.default
      session[:voice_opened_at] = Time.current.iso8601(6) # fresh GET; Speaks accumulate after
      @transcript_turns = PracticeAttempt.none
    end
  end
end

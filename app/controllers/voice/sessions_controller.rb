# frozen_string_literal: true

module Voice
  class SessionsController < ApplicationController
    def show
      @problem = Typing::ProblemFixture.default
      @practice_session = Practice::VoiceSession.start(user: Current.user, problem: @problem)
      session[:practice_session_id] = @practice_session.id
      @transcript_turns = PracticeAttempt.none
    end

    def finish
      ps = Current.user.practice_sessions.find_by(id: session[:practice_session_id])
      Practice::VoiceSession.finish(session: ps, buffer: params[:buffer]) if ps
      session.delete(:practice_session_id)
      redirect_to root_path, notice: "Practice session saved (text only)."
    end
  end
end

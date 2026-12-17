# frozen_string_literal: true

module History
  class SessionsController < ApplicationController
    def index
      @sessions = Current.user.practice_sessions.newest_first
        .joins(:practice_attempts).distinct.includes(:practice_attempts)
    end

    def show
      @session = Current.user.practice_sessions.find(params[:id])
      @turns = @session.practice_attempts.order(:id)
    end
  end
end

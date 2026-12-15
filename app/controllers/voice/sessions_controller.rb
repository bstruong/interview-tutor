# frozen_string_literal: true

module Voice
  class SessionsController < ApplicationController
    def show
      @problem = Typing::ProblemFixture.default
    end
  end
end

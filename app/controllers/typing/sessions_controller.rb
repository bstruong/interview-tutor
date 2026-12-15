# frozen_string_literal: true

module Typing
  class SessionsController < ApplicationController
    def show
      @problem = ProblemFixture.default
    end
  end
end

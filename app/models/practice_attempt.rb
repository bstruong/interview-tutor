# frozen_string_literal: true

class PracticeAttempt < ApplicationRecord
  belongs_to :user

  validates :learner_text, :coach_text, presence: true
end

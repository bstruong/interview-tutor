# frozen_string_literal: true

class PracticeAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :practice_session, optional: true

  validates :learner_text, :coach_text, presence: true
end

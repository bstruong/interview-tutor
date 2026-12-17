# frozen_string_literal: true

class PracticeSession < ApplicationRecord
  belongs_to :user
  has_many :practice_attempts, dependent: :nullify

  validates :problem_title, :problem_slug, :started_at, presence: true

  scope :newest_first, -> { order(started_at: :desc, id: :desc) }

  def finished? = finished_at.present?
end

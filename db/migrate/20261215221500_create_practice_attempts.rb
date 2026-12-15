# frozen_string_literal: true

class CreatePracticeAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :practice_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.text :learner_text, null: false
      t.text :coach_text, null: false

      t.timestamps
    end
  end
end

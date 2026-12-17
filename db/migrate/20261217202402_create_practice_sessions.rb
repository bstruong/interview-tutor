# frozen_string_literal: true

class CreatePracticeSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :practice_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :problem_title, null: false
      t.string :problem_slug, null: false
      t.text :final_buffer
      t.datetime :started_at, null: false
      t.datetime :finished_at
      t.timestamps
    end
    add_reference :practice_attempts, :practice_session, foreign_key: true
  end
end

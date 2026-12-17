# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_17_202402) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "practice_attempts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "learner_text", null: false
    t.text "coach_text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "practice_session_id"
    t.index ["practice_session_id"], name: "index_practice_attempts_on_practice_session_id"
    t.index ["user_id"], name: "index_practice_attempts_on_user_id"
  end

  create_table "practice_sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "problem_title", null: false
    t.string "problem_slug", null: false
    t.text "final_buffer"
    t.datetime "started_at", null: false
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_practice_sessions_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "practice_attempts", "practice_sessions"
  add_foreign_key "practice_attempts", "users"
  add_foreign_key "practice_sessions", "users"
  add_foreign_key "sessions", "users"
end

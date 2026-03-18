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

ActiveRecord::Schema[8.1].define(version: 2026_03_18_162156) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "badges", force: :cascade do |t|
    t.string "condition_type"
    t.integer "condition_value"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "icon"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "brand_offers", force: :cascade do |t|
    t.boolean "active"
    t.bigint "brand_id", null: false
    t.integer "category_ids", default: [], array: true
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "points_required"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_brand_offers_on_brand_id"
  end

  create_table "brands", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "logo"
    t.string "name"
    t.datetime "updated_at", null: false
    t.string "website"
  end

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "icon"
    t.string "name"
    t.string "slug"
    t.datetime "updated_at", null: false
  end

  create_table "daily_challenges", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.date "challenge_date"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "difficulty"
    t.integer "points_value"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_daily_challenges_on_category_id"
  end

  create_table "goal_brand_offers", force: :cascade do |t|
    t.bigint "brand_offer_id", null: false
    t.datetime "created_at", null: false
    t.bigint "goal_id", null: false
    t.bigint "step_id"
    t.datetime "updated_at", null: false
    t.index ["brand_offer_id"], name: "index_goal_brand_offers_on_brand_offer_id"
    t.index ["goal_id"], name: "index_goal_brand_offers_on_goal_id"
  end

  create_table "goals", force: :cascade do |t|
    t.boolean "ai_generated_steps"
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "goal_type"
    t.integer "mood"
    t.decimal "progress_percentage"
    t.integer "source"
    t.integer "status"
    t.date "target_date"
    t.integer "term"
    t.integer "time_available"
    t.string "title"
    t.integer "total_points"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["category_id"], name: "index_goals_on_category_id"
    t.index ["user_id"], name: "index_goals_on_user_id"
  end

  create_table "onboarding_sessions", force: :cascade do |t|
    t.boolean "completed"
    t.datetime "created_at", null: false
    t.jsonb "generated_steps"
    t.jsonb "quiz_data"
    t.text "raw_goal"
    t.string "session_token"
    t.integer "step"
    t.datetime "updated_at", null: false
  end

  create_table "point_transactions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "pointable_id", null: false
    t.string "pointable_type", null: false
    t.integer "points"
    t.string "reason"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["pointable_type", "pointable_id"], name: "index_point_transactions_on_pointable"
    t.index ["user_id"], name: "index_point_transactions_on_user_id"
  end

  create_table "quiz_answers", force: :cascade do |t|
    t.string "answer"
    t.boolean "correct"
    t.datetime "created_at", null: false
    t.bigint "quiz_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["quiz_id"], name: "index_quiz_answers_on_quiz_id"
    t.index ["user_id"], name: "index_quiz_answers_on_user_id"
  end

  create_table "quizzes", force: :cascade do |t|
    t.string "correct_answer"
    t.datetime "created_at", null: false
    t.jsonb "options"
    t.integer "points_value"
    t.text "question"
    t.bigint "quizzable_id", null: false
    t.string "quizzable_type", null: false
    t.datetime "updated_at", null: false
    t.index ["quizzable_type", "quizzable_id"], name: "index_quizzes_on_quizzable"
  end

  create_table "steps", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "difficulty"
    t.bigint "goal_id", null: false
    t.integer "points_value"
    t.integer "position"
    t.decimal "progress_weight"
    t.integer "sort_mode"
    t.integer "status"
    t.integer "time_required"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["goal_id"], name: "index_steps_on_goal_id"
  end

  create_table "sub_steps", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "difficulty"
    t.integer "points_value"
    t.integer "position"
    t.decimal "progress_weight"
    t.integer "status"
    t.bigint "step_id", null: false
    t.integer "time_required"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["step_id"], name: "index_sub_steps_on_step_id"
  end

  create_table "user_badges", force: :cascade do |t|
    t.bigint "badge_id", null: false
    t.datetime "created_at", null: false
    t.datetime "earned_at"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["badge_id"], name: "index_user_badges_on_badge_id"
    t.index ["user_id"], name: "index_user_badges_on_user_id"
  end

  create_table "user_daily_challenges", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "daily_challenge_id", null: false
    t.integer "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["daily_challenge_id"], name: "index_user_daily_challenges_on_daily_challenge_id"
    t.index ["user_id"], name: "index_user_daily_challenges_on_user_id"
  end

  create_table "user_points", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "level"
    t.integer "total_points"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_points_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "brand_offers", "brands"
  add_foreign_key "daily_challenges", "categories"
  add_foreign_key "goal_brand_offers", "brand_offers"
  add_foreign_key "goal_brand_offers", "goals"
  add_foreign_key "goals", "categories"
  add_foreign_key "goals", "users"
  add_foreign_key "point_transactions", "users"
  add_foreign_key "quiz_answers", "quizzes"
  add_foreign_key "quiz_answers", "users"
  add_foreign_key "steps", "goals"
  add_foreign_key "sub_steps", "steps"
  add_foreign_key "user_badges", "badges"
  add_foreign_key "user_badges", "users"
  add_foreign_key "user_daily_challenges", "daily_challenges"
  add_foreign_key "user_daily_challenges", "users"
  add_foreign_key "user_points", "users"
end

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

ActiveRecord::Schema[8.0].define(version: 2026_06_14_160906) do
  create_table "memberships", force: :cascade do |t|
    t.integer "team_id", null: false
    t.integer "user_id", null: false
    t.string "role", default: "member", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id", "user_id"], name: "index_memberships_on_team_id_and_user_id", unique: true
    t.index ["team_id"], name: "index_memberships_on_team_id"
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "notification_logs", force: :cascade do |t|
    t.integer "subscription_id", null: false
    t.integer "threshold_days", null: false
    t.datetime "sent_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subscription_id", "threshold_days"], name: "idx_notif_logs_sub_threshold", unique: true
    t.index ["subscription_id"], name: "index_notification_logs_on_subscription_id"
  end

  create_table "notification_rules", force: :cascade do |t|
    t.integer "team_id", null: false
    t.text "thresholds_days", default: "[60,30,14,7]", null: false
    t.text "recipient_emails", default: "[]", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_notification_rules_on_team_id", unique: true
  end

  create_table "product_cycles", force: :cascade do |t|
    t.integer "product_id", null: false
    t.string "cycle", null: false
    t.date "release_date"
    t.date "eol_date"
    t.date "lts_date"
    t.date "support_end_date"
    t.string "latest_version"
    t.date "latest_release_date"
    t.boolean "extended_support", default: false, null: false
    t.string "link"
    t.boolean "already_eol", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["eol_date"], name: "index_product_cycles_on_eol_date"
    t.index ["product_id", "cycle"], name: "index_product_cycles_on_product_id_and_cycle", unique: true
    t.index ["product_id"], name: "index_product_cycles_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "category"
    t.datetime "last_synced_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_products_on_slug", unique: true
  end

  create_table "subscriptions", force: :cascade do |t|
    t.integer "team_id", null: false
    t.integer "product_id", null: false
    t.integer "product_cycle_id", null: false
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_cycle_id"], name: "index_subscriptions_on_product_cycle_id"
    t.index ["product_id"], name: "index_subscriptions_on_product_id"
    t.index ["team_id", "product_cycle_id"], name: "index_subscriptions_on_team_id_and_product_cycle_id", unique: true
    t.index ["team_id"], name: "index_subscriptions_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "name"
    t.string "google_uid", null: false
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["google_uid"], name: "index_users_on_google_uid", unique: true
  end

  add_foreign_key "memberships", "teams"
  add_foreign_key "memberships", "users"
  add_foreign_key "notification_logs", "subscriptions"
  add_foreign_key "notification_rules", "teams"
  add_foreign_key "product_cycles", "products"
  add_foreign_key "subscriptions", "product_cycles"
  add_foreign_key "subscriptions", "products"
  add_foreign_key "subscriptions", "teams"
end

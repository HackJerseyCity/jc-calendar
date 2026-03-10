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

ActiveRecord::Schema[8.1].define(version: 2026_03_10_120245) do
  create_table "admin_users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.string "password_digest"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
  end

  create_table "agencies", force: :cascade do |t|
    t.string "calendar_url"
    t.datetime "created_at", null: false
    t.string "documents_url"
    t.datetime "last_scraped_at"
    t.string "name"
    t.boolean "scrape_enabled", default: false, null: false
    t.string "slug"
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["slug"], name: "index_agencies_on_slug", unique: true
  end

  create_table "agenda_items", force: :cascade do |t|
    t.integer "agency_id", null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.string "document_url"
    t.date "published_on"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["agency_id", "title", "published_on"], name: "idx_agenda_items_uniqueness", unique: true
    t.index ["agency_id"], name: "index_agenda_items_on_agency_id"
  end

  create_table "events", force: :cascade do |t|
    t.integer "agency_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "ends_at"
    t.string "location"
    t.string "source_uid"
    t.string "source_url"
    t.datetime "starts_at"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["agency_id", "source_uid"], name: "index_events_on_agency_id_and_source_uid", unique: true
    t.index ["agency_id"], name: "index_events_on_agency_id"
  end

  create_table "scrape_logs", force: :cascade do |t|
    t.integer "agency_id", null: false
    t.datetime "created_at", null: false
    t.text "error_message"
    t.datetime "finished_at"
    t.integer "items_created"
    t.integer "items_found"
    t.integer "items_updated"
    t.string "job_type"
    t.datetime "started_at"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["agency_id"], name: "index_scrape_logs_on_agency_id"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object", limit: 1073741823
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "agenda_items", "agencies"
  add_foreign_key "events", "agencies"
  add_foreign_key "scrape_logs", "agencies"
end

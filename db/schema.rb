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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_120000) do
  create_table "apps", force: :cascade do |t|
    t.string "name", limit: 20, null: false
    t.string "email", limit: 40, null: false
    t.string "single_access_token", null: false
    t.datetime "created_at", precision: nil, null: false
    t.index ["name"], name: "index_apps_on_name", unique: true
    t.index ["single_access_token"], name: "index_apps_on_single_access_token", unique: true
  end

  create_table "channels", force: :cascade do |t|
    t.integer "app_id", null: false
    t.string "name", limit: 40, null: false
    t.string "title", limit: 150, null: false
    t.datetime "created_at", precision: nil, null: false
    t.index ["app_id", "name"], name: "index_channels_on_app_id_and_name", unique: true
  end

  create_table "messages", force: :cascade do |t|
    t.integer "channel_id", null: false
    t.string "kind", limit: 40
    t.string "title", limit: 80
    t.string "author", limit: 80
    t.string "text", limit: 300, null: false
    t.string "url", limit: 150
    t.datetime "created_at", precision: nil, null: false
    t.string "unique_id"
    t.index ["channel_id", "created_at"], name: "index_messages_on_channel_id_and_created_at"
    t.index ["channel_id", "unique_id"], name: "index_messages_on_channel_id_and_unique_id", unique: true
  end
end

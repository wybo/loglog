# Apps no longer log in with a password and a session: they send their API
# key (the single_access_token) with each message. The subscriptions of users
# were never used (LogiLogi mails its own users), so they are gone too.
class ApiKeysForApps < ActiveRecord::Migration[8.1]
  def change
    change_table :apps, bulk: true do |t|
      t.remove :crypted_password, type: :string
      t.remove :password_salt, type: :string
      t.remove :persistence_token, type: :string, null: false
      t.remove :last_login_at, type: :datetime
      t.index :name, unique: true
      t.index :single_access_token, unique: true
    end

    drop_table :sessions do |t|
      t.string :session_id, null: false
      t.text :data
      t.timestamps
      t.index :session_id
      t.index :updated_at
    end

    drop_table :subscriptions do |t|
      t.integer :user_id, null: false
      t.integer :channel_id, null: false
      t.string :format, limit: 10, null: false
    end

    drop_table :users do |t|
      t.integer :remote_id, null: false
      t.string :persistence_token, null: false
      t.string :perishable_token, default: "", null: false
      t.datetime :last_login_at
      t.datetime :created_at, null: false
    end

    add_index :channels, %i[app_id name], unique: true
    add_index :messages, %i[channel_id created_at]
    add_index :messages, %i[channel_id unique_id], unique: true
  end
end

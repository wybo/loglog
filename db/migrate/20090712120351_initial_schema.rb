class InitialSchema < ActiveRecord::Migration
  def self.up
    create_table :messages do |t|
      t.references :channel, :null => false
      t.string   :kind, :limit => 40
      t.string   :title, :limit => 80
      t.string   :author, :limit => 80
      t.string   :text, :limit => 300, :null => false
      t.string   :url, :limit => 150
      t.datetime :created_at, :null => false
    end

    create_table :subscriptions do |t|
      t.references :user, :null => false
      t.references :channel, :null => false
      t.string   :format, :limit => 10, :null => false
    end

    create_table :channels do |t|
      t.references :app, :null => false
      t.string   :name, :limit => 40, :null => false
      t.string   :title, :limit => 150, :null => false
      t.datetime :created_at, :null => false
    end

    create_table :users do |t|
      t.integer  :remote_id, :null => false
      t.string   :persistence_token, :null => false
      t.string   :perishable_token, :default => "", :null => false
      t.datetime :last_login_at
      t.datetime :created_at, :null => false
    end

    create_table :apps do |t|
      t.string   :name, :limit => 20, :null => false
      t.string   :email, :limit => 40, :null => false
      t.string   :crypted_password
      t.string   :password_salt
      t.string   :persistence_token, :null => false
      t.string   :single_access_token, :null => false
      t.datetime :last_login_at
      t.datetime :created_at, :null => false
    end
  end

  def self.down
    drop_table :messages
    drop_table :subscriptions
    drop_table :channels
    drop_table :users
    drop_table :apps
  end
end

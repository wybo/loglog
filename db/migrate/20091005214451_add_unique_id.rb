class AddUniqueId < ActiveRecord::Migration
  def self.up
    add_column :messages, :unique_id, :string
  end

  def self.down
    remove_column :messages, :unique_id
  end
end

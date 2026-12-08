class AddUniqueId < ActiveRecord::Migration[4.2]
  def self.up
    add_column :messages, :unique_id, :string
  end

  def self.down
    remove_column :messages, :unique_id
  end
end

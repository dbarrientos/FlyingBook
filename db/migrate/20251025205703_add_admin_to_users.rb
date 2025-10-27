class AddAdminToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :full_name, :string
    add_column :users, :admin, :boolean, default: false
    add_column :users, :banned, :boolean, default: false
  end
end

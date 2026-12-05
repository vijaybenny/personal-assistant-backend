
class AddPreferredLocationToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :preferred_location_name, :string
    add_column :users, :preferred_latitude, :decimal,
               precision: 10, scale: 7
    add_column :users, :preferred_longitude, :decimal,
               precision: 10, scale: 7
  end
end

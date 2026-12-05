class AddActiveToWardrobeItems < ActiveRecord::Migration[8.1]
  def change
    add_column :wardrobe_items, :active, :boolean
    add_index :wardrobe_items, :active
  end
end

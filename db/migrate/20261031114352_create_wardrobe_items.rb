class CreateWardrobeItems < ActiveRecord::Migration[8.0]
  def change
    create_table :wardrobe_items do |t|
      t.references :user, null: false, foreign_key: true

      t.string :name
      t.string :category, null: false
      t.string :subcategory
      t.string :brand
      t.string :color
      t.text :description

      t.timestamps
    end
  end
end
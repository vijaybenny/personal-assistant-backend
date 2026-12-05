class CreateOutfitRecommendationConversationsWardrobeItems < ActiveRecord::Migration[8.1]
  def change
    create_table :outfit_recommendation_conversations_wardrobe_items, id: false do |t|
      t.references :outfit_recommendation_conversation,
                  null: false,
                  foreign_key: true,
                  index: { name: "index_rec_conversations_items_on_conversation_id" }

      t.references :wardrobe_item,
                  null: false,
                  foreign_key: true,
                  index: { name: "index_rec_conversations_items_on_item_id" }
    end

    add_index :outfit_recommendation_conversations_wardrobe_items,
              [:outfit_recommendation_conversation_id, :wardrobe_item_id],
              unique: true,
              name: "index_rec_conversations_items_unique"
  end
end

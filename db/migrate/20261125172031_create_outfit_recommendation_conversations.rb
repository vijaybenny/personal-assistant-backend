class CreateOutfitRecommendationConversations < ActiveRecord::Migration[8.1]
  def change
    create_table :outfit_recommendation_conversations do |t|
      t.references :user, null: false, foreign_key: true
      t.text :message, null: false
      t.string :occasion

      t.timestamps
    end
  end
end

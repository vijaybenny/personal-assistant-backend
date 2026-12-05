module OutfitRecommendationConversations
  class Service < ApplicationService
    def index(params = {})
      result = Api::PaginationService.new(collection, params).call

      success(result.records, meta: result.pagination)
    end

    def show(id)
      success(find_conversation(id))
    end

    private

    def collection
      current_user.outfit_recommendation_conversations
                  .includes(:wardrobe_items)
                  .order(created_at: :desc)
    end

    def find_conversation(id)
      find_record(collection, id)
    end
  end
end
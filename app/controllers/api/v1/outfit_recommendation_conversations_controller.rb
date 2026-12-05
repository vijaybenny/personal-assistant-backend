module Api
  module V1
    class OutfitRecommendationConversationsController < BaseController
      def index
        render_response(resource_service.index(params))
      end

      def show
        render_response(resource_service.show(params[:id]))
      end
    end
  end
end
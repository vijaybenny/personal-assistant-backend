module Api
    module V1
        class OutfitRecommendationsController < BaseController
            def create
                render_response(resource_service.create(resource_params))
            end
        end
    end
end
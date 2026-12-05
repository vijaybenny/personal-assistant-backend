module Api
  module V1
    class WardrobeItemsController < BaseController
      def index
        render_response(resource_service.index(params))
      end

      def show
        render_response(resource_service.show(params[:id]))
      end

      def create
        render_response(resource_service.create(resource_params))
      end

      def update
        render_response(resource_service.update(params[:id], resource_params))
      end

      def destroy
        render_response(resource_service.destroy(params[:id]))
      end

      def meta
        render_response(resource_service.meta)
      end
    end
  end
end
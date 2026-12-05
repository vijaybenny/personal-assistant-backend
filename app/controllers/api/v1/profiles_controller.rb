
module Api
  module V1
    class ProfilesController < BaseController
      before_action :authenticate_user!

      def show
        render_response(resource_service.show)
      end

      def update
        render_response(resource_service.update(resource_params))
      end

      private

      def profile_params
        params.permit(
          :name,
          :preferred_location_name,
          :preferred_latitude,
          :preferred_longitude
        )
      end

      def user_data
        {
          id: current_user.id,
          name: current_user.name,
          email: current_user.email,
          preferred_location: {
            name: current_user.preferred_location_name,
            latitude: current_user.preferred_latitude,
            longitude: current_user.preferred_longitude
          }
        }
      end
    end
  end
end

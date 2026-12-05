module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      respond_to :json

      def create
        build_resource(sign_up_params)

        if resource.save
          sign_in(resource_name, resource, store: false)

          render json: {
            success: true,
            message: "Registration successful",
            data: {
              user: {
                id: resource.id,
                name: resource.name,
                email: resource.email
              }
            }
          }, status: :created
        else
          render json: {
            success: false,
            message: "Registration failed",
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def sign_up_params
        params.require(:user).permit(
          :name,
          :email,
          :password
        )
      end
    end
  end
end
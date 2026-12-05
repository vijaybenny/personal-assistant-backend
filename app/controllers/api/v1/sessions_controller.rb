module Api
  module V1
    class SessionsController < Devise::SessionsController
      respond_to :json

      def create
        self.resource = warden.authenticate!(auth_options)

        sign_in(resource_name, resource, store: false)

        render json: {
          success: true,
          message: "Login successful",
          data: {
            user: {
              id: resource.id,
              email: resource.email
            }
          }
        }, status: :ok
      end

      def destroy
        sign_out(resource_name)

        render json: {
          success: true,
          message: "Logout successful"
        }, status: :ok
      end

      private

      def respond_to_on_destroy(*_args)
        head :no_content
      end
    end
  end
end

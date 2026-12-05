
module Api
  module V1
    class PasswordsController < Devise::PasswordsController
      respond_to :json

      def create
        self.resource = resource_class.send_reset_password_instructions(
          email: params[:email]
        )

        render json: {
          success: true,
          message: "If an account exists with that email, password reset instructions have been sent."
        }, status: :ok
      end

      def update
        self.resource = resource_class.reset_password_by_token(
          reset_password_params
        )

        if resource.errors.empty?
          render json: {
            success: true,
            message: "Password has been reset successfully"
          }, status: :ok
        else
          render json: {
            success: false,
            message: "Password reset failed",
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def reset_password_params
        params.permit(
          :reset_password_token,
          :password,
          :password_confirmation
        )
      end
    end
  end
end

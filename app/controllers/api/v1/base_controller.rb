module Api
  module V1
    class BaseController < ApplicationController
      include Api::ParameterHandler

      rescue_from Ai::Clients::GeminiClient::APIError,
              with: :render_ai_provider_error

      before_action :authenticate_user!

      def current_user
        super || development_test_user
      end

      private

      def development_test_user
        return unless Rails.env.development?

        email = ENV["DEV_TEST_USER_EMAIL"]
        return if email.blank?

        User.find_by!(email: email)
      end

      def resource_service
        @resource_service ||= begin
          name = service_class_name ||
                 "#{controller_name.classify.pluralize}::Service"

          service_class = name.safe_constantize

          raise NameError, "Service not found: #{name}" unless service_class

          service_class.new(current_user)
        end
      end

      def service_class_name
        nil
      end

      def render_response(response)
        if response.no_content?
          head :no_content
        else
          render json: response.body, status: response.status
        end
      end

      def render_ai_provider_error(error)
        status = Rack::Utils.status_code(error.http_status)

        render json: {
          success: false,
          message: error.message,
          errors: [
            {
              code: error.provider_code,
              status: error.provider_status
            }
          ]
        }, status: status
      end
    end
  end
end
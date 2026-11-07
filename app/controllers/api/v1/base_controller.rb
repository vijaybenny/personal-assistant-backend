module Api
  module V1
    class BaseController < ApplicationController
      include Api::ParameterHandler

      before_action :authenticate_user!

      private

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
    end
  end
end
module Api
  module ParameterHandler
    extend ActiveSupport::Concern

    private

    def resource_params
      config_class = parameter_config_class

      raise NameError, "Parameter config not found: #{parameter_config_name}" unless config_class

      params.require(parameter_key).permit(*config_class.permitted_attributes)
    end

    def parameter_key
      controller_name.singularize
    end

    def parameter_config_name
      "ParameterConfigs::Api::V1::#{controller_name.classify}"
    end

    def parameter_config_class
      parameter_config_name.safe_constantize
    end
  end
end
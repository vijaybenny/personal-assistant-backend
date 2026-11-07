module Api
  class SerializerResolver
    def self.resolve(service_class)
      resource_name = service_class.module_parent_name.singularize
      serializer_name = "#{resource_name}Serializer"

      serializer_class = serializer_name.safe_constantize

      raise NameError, "Serializer not found: #{serializer_name}" unless serializer_class

      serializer_class
    end
  end
end
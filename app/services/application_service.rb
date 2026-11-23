require "ostruct"

class ApplicationService
  class_attribute :serializer_class, instance_accessor: false

  def initialize(current_user, serializer: nil)
    @current_user = current_user
    @serializer_class = serializer || self.class.serializer_class ||
                        Api::SerializerResolver.resolve(self.class)
  end

  def self.serializer(klass)
    self.serializer_class = klass
  end

  private

  attr_reader :current_user, :serializer_class

  # Standard success response
  def success(resource = nil, message: "Success", status: :ok, meta: {})
    Api::Response.new(
      success: true,
      message: message,
      data: serialize(resource),
      meta: meta,
      status: status
    )
  end

  # Standard no-content response
  def no_content(message: "Resource deleted successfully")
    Api::Response.new(
      success: true,
      message: message,
      data: nil,
      status: :no_content
    )
  end

  # Serialize a single record or collection
  def serialize(resource)
    return nil if resource.nil?

    if resource.is_a?(Array) || resource.is_a?(ActiveRecord::Relation)
      serializer_class.new(resource, is_collection: true).serializable_hash.fetch(:data)
    else
      serializer_class.new(resource).serializable_hash.fetch(:data)
    end
  end

  # Standard record lookup
  def find_record(scope, id)
    scope.find(id)
  end

  # Standard persistence
  def create_record(scope, attributes)
    scope.create!(attributes)
  end

  def update_record(record, attributes)
    record.update!(attributes)
    record
  end

  def destroy_record(record)
    record.destroy!
    record
  end
end

module Api
  class ResponseBuilder
    def initialize(resource:, serializer:, meta: nil, status: :ok)
      @resource = resource
      @serializer = serializer
      @meta = meta
      @status = status
    end

    def call
      data =
        if @resource.respond_to?(:to_ary)
          @serializer.render_collection(@resource)
        else
          @serializer.render(@resource)
        end

      Response.new(
        data: data,
        meta: @meta,
        status: @status
      )
    end
  end
end
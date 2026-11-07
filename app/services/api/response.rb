module Api
  class Response
    attr_reader :success, :message, :data, :meta, :errors, :status

    def initialize(
      success:,
      message: nil,
      data: nil,
      meta: {},
      errors: [],
      status: :ok
    )
      @success = success
      @message = message
      @data = data
      @meta = meta || {}
      @errors = errors || []
      @status = status
    end

    def success?
      success
    end

    def no_content?
      status.to_sym == :no_content
    end

    def body
      response = {
        success: success,
        message: message,
        data: data,
        meta: meta
      }

      response[:errors] = errors if errors.any?

      response
    end
  end
end
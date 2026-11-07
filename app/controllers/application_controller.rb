class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from ActionController::ParameterMissing, with: :parameter_missing

  private

  def record_not_found(exception)
    render_error(
      message: exception.message,
      status: :not_found
    )
  end

  def record_invalid(exception)
    render_error(
      message: "Validation failed",
      errors: exception.record.errors.full_messages,
      status: :unprocessable_entity
    )
  end

  def parameter_missing(exception)
    render_error(
      message: exception.message,
      status: :bad_request
    )
  end

  def render_error(message:, status:, errors: [])
    render json: {
      success: false,
      message: message,
      errors: errors
    }, status: status
  end
end
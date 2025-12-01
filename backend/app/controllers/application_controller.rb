class ApplicationController < ActionController::API
  respond_to :json

  before_action :validate_content_type, if: -> { request.post? || request.put? || request.patch? }
  before_action :validate_accept_header

  private

  def validate_content_type
    return if request.media_type == 'application/json'

    render json: { error: 'Invalid Data', code: 'invalid_content_type' }, status: :unsupported_media_type
  end

  def validate_accept_header
    accept_header = request.headers['Accept']
    return unless accept_header.present? && accept_header.exclude?('application/json') && accept_header != '*/*'

    render json: { error: 'Invalid Data', code: 'invalid_accept' }, status: :not_acceptable
  end
end

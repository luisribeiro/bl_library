module AuthHelper
  def auth_headers(user)
    token = generate_jwt_token(user)
    json_headers.merge('Authorization' => "Bearer #{token}")
  end

  def json_headers
    { 'Accept' => 'application/json', 'Content-Type' => 'application/json' }
  end

  private

  def generate_jwt_token(user)
    payload = {
      'jti' => user.jti,
      'exp' => 24.hours.from_now.to_i,
      'scp' => 'user',
      'sub' => user.id.to_s
    }.merge(user.jwt_payload)

    secret = Rails.application.credentials.devise_jwt_secret_key ||
             ENV.fetch('DEVISE_JWT_SECRET_KEY', 'default-secret-key-change-in-production')
    JWT.encode(payload, secret, 'HS256')
  end
end

RSpec.configure do |config|
  config.include AuthHelper, type: :request
end

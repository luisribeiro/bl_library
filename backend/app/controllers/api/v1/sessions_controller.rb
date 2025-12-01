module Api
  module V1
    class SessionsController < Devise::SessionsController
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        token = generate_jwt_token(resource)
        render json: {
          message: 'Logged in successfully',
          user: UserSerializer.new(resource).serializable_hash[:data][:attributes],
          token: token
        }, status: :ok
      end

      def respond_to_on_destroy
        if current_user
          render json: { message: 'Logged out successfully' }, status: :ok
        else
          render json: { error: "Couldn't find an active session" }, status: :unauthorized
        end
      end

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
  end
end

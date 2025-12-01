module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      respond_to :json

      def create
        build_resource(sign_up_params)
        resource.role = 'member'

        resource.save
        yield resource if block_given?

        if resource.persisted?
          respond_with resource, location: after_sign_up_path_for(resource)
        else
          clean_up_passwords resource
          set_minimum_password_length
          respond_with resource
        end
      end

      private

      def respond_with(resource, _opts = {})
        if resource.persisted?
          token = generate_jwt_token(resource)
          render json: {
            message: 'Signed up successfully',
            user: UserSerializer.new(resource).serializable_hash[:data][:attributes],
            token: token
          }, status: :created
        else
          render json: {
            error: 'Sign up failed',
            errors: resource.errors.full_messages
          }, status: :unprocessable_content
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

      def sign_up_params
        params.expect(user: %i[email password password_confirmation name])
      end
    end
  end
end

module Api
  module V1
    class PasswordsController < Devise::PasswordsController
      respond_to :json

      def create
        email = resource_params[:email]
        self.resource = resource_class.find_or_initialize_with_errors([:email], { email: email }, :not_found)

        PasswordResetEmailJob.perform_later(resource.id) if resource.persisted?

        yield resource if block_given?

        if successfully_sent?(resource)
          render json: { message: 'Reset password instructions sent to your email' }, status: :ok
        else
          render json: {
            error: 'Unable to send reset instructions',
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def update
        self.resource = resource_class.reset_password_by_token(resource_params)
        yield resource if block_given?

        if resource.errors.empty?
          render json: { message: 'Password has been reset successfully' }, status: :ok
        else
          render json: {
            error: 'Unable to reset password',
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def resource_params
        params.require(:user).permit(:email, :reset_password_token, :password, :password_confirmation)
      end
    end
  end
end

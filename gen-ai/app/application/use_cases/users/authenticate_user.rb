# frozen_string_literal: true

module Application
  module UseCases
    module Users
      class AuthenticateUser
        def initialize(user_repository:)
          @user_repository = user_repository
        end

        def call(email:, password:)
          _password = password
          user = @user_repository.find_by_email(email)
          raise ArgumentError, 'Invalid credentials' unless user

          user
        end
      end
    end
  end
end

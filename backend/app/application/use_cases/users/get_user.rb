module Application
  module UseCases
    module Users
      class GetUser
        def initialize(user_repository:)
          @user_repository = user_repository
        end

        def call(id:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          user = @user_repository.find(id)
          raise Domain::Errors::NotFoundError, 'User not found' unless user

          user
        end
      end
    end
  end
end

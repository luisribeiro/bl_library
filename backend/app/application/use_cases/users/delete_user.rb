module Application
  module UseCases
    module Users
      class DeleteUser
        def initialize(user_repository:, borrowing_repository:)
          @user_repository = user_repository
          @borrowing_repository = borrowing_repository
        end

        def call(id:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          existing_user = @user_repository.find(id)
          raise Domain::Errors::NotFoundError, 'User not found' unless existing_user

          raise Domain::Errors::UserHasActiveBorrowingsError if @borrowing_repository.active_borrowings?(user_id: id)

          @user_repository.delete(id)
        end
      end
    end
  end
end

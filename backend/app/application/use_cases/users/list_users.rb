module Application
  module UseCases
    module Users
      class ListUsers
        def initialize(user_repository:)
          @user_repository = user_repository
        end

        def call(current_user:, page: 1, per_page: 20, role: nil)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          @user_repository.all(page: page, per_page: per_page, role: role)
        end
      end
    end
  end
end

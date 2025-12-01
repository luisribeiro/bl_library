module Application
  module UseCases
    module Borrowings
      class ListBorrowings
        def initialize(borrowing_repository:)
          @borrowing_repository = borrowing_repository
        end

        def call(current_user:, status: nil, page: 1, per_page: 20)
          if current_user.librarian?
            @borrowing_repository.all_borrowings(status: status, page: page, per_page: per_page)
          else
            @borrowing_repository.user_borrowings(
              user_id: current_user.id,
              status: status,
              page: page,
              per_page: per_page
            )
          end
        end
      end
    end
  end
end

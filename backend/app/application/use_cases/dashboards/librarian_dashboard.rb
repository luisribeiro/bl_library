module Application
  module UseCases
    module Dashboards
      class LibrarianDashboard
        def initialize(book_repository:, borrowing_repository:)
          @book_repository = book_repository
          @borrowing_repository = borrowing_repository
        end

        def call(current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          CacheService.fetch(CacheService.dashboard_key, expires_in: CacheService::DASHBOARD_TTL) do
            {
              total_books: @book_repository.count,
              total_borrowed: @borrowing_repository.active_count,
              due_today_count: @borrowing_repository.due_today_count,
              overdue_count: @borrowing_repository.overdue_count
            }
          end
        end
      end
    end
  end
end

module Api
  module V1
    class DashboardsController < BaseController
      def show
        raise Domain::Errors::UnauthorizedError unless current_user_entity.librarian?

        use_case = Application::UseCases::Dashboards::LibrarianDashboard.new(
          book_repository: book_repository,
          borrowing_repository: borrowing_repository
        )
        result = use_case.call(current_user: current_user_entity)

        render json: {
          data: {
            type: 'librarian_dashboard',
            attributes: {
              total_books: result[:total_books],
              total_borrowed: result[:total_borrowed],
              due_today_count: result[:due_today_count],
              overdue_count: result[:overdue_count]
            }
          }
        }
      end
    end
  end
end

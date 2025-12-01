module Api
  module V1
    class BorrowingsController < BaseController
      def index
        use_case = Application::UseCases::Borrowings::ListBorrowings.new(
          borrowing_repository: borrowing_repository
        )
        result = use_case.call(
          current_user: current_user_entity,
          status: params[:status],
          **pagination_params
        )
        render json: serialize_borrowings(result)
      end

      def create
        use_case = Application::UseCases::Borrowings::BorrowBook.new(
          book_repository: book_repository,
          borrowing_repository: borrowing_repository
        )
        borrowing = use_case.call(book_id: borrowing_params[:book_id], current_user: current_user_entity)
        render json: {
          data: BorrowingSerializer.new(borrowing).serializable_hash[:data][:attributes]
        }, status: :created
      end

      def return
        use_case = Application::UseCases::Borrowings::ReturnBook.new(
          book_repository: book_repository,
          borrowing_repository: borrowing_repository
        )
        borrowing = use_case.call(borrowing_id: params[:id], current_user: current_user_entity)
        render json: { data: BorrowingSerializer.new(borrowing).serializable_hash[:data][:attributes] }
      end

      private

      def borrowing_params
        params.expect(borrowing: [:book_id])
      end

      def serialize_borrowings(result)
        {
          data: result[:borrowings].map { |b| BorrowingSerializer.new(b).serializable_hash[:data][:attributes] },
          meta: {
            total: result[:total],
            page: result[:page],
            per_page: result[:per_page],
            total_pages: result[:total_pages]
          }
        }
      end
    end
  end
end

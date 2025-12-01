module Api
  module V1
    class BooksController < BaseController
      skip_before_action :authenticate_user!, only: %i[index show]

      def index
        use_case = Application::UseCases::Books::ListBooks.new(book_repository: book_repository)
        result = use_case.call(query: params[:q], **pagination_params)
        render json: serialize_books(result)
      end

      def show
        use_case = Application::UseCases::Books::GetBook.new(book_repository: book_repository)
        book = use_case.call(id: params[:id])
        render json: { data: BookSerializer.new(book).serializable_hash[:data][:attributes] }
      end

      def create
        use_case = Application::UseCases::Books::CreateBook.new(book_repository: book_repository)
        book = use_case.call(params: book_params, current_user: current_user_entity)
        render json: { data: BookSerializer.new(book).serializable_hash[:data][:attributes] }, status: :created
      end

      def update
        use_case = Application::UseCases::Books::UpdateBook.new(book_repository: book_repository)
        book = use_case.call(id: params[:id], params: book_params, current_user: current_user_entity)
        render json: { data: BookSerializer.new(book).serializable_hash[:data][:attributes] }
      end

      def destroy
        use_case = Application::UseCases::Books::DeleteBook.new(book_repository: book_repository)
        use_case.call(id: params[:id], current_user: current_user_entity)
        head :no_content
      end

      private

      def book_params
        params.expect(book: %i[title author genre isbn total_copies])
      end

      def serialize_books(result)
        {
          data: result[:books].map { |b| BookSerializer.new(b).serializable_hash[:data][:attributes] },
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

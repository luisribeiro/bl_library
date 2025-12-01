module Application
  module UseCases
    module Books
      class CreateBook
        def initialize(book_repository:)
          @book_repository = book_repository
        end

        def call(params:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          book = Domain::Entities::Book.new(
            title: params[:title],
            author: params[:author],
            genre: params[:genre],
            isbn: params[:isbn],
            total_copies: params[:total_copies] || 1,
            available_copies: params[:total_copies] || 1
          )

          result = @book_repository.save(book)
          CacheService.clear_books_cache
          result
        end
      end
    end
  end
end

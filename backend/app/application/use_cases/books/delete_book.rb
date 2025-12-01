module Application
  module UseCases
    module Books
      class DeleteBook
        def initialize(book_repository:)
          @book_repository = book_repository
        end

        def call(id:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          existing_book = @book_repository.find(id)
          raise Domain::Errors::NotFoundError, 'Book not found' unless existing_book

          @book_repository.delete(id)
          CacheService.clear_books_cache
        end
      end
    end
  end
end

module Application
  module UseCases
    module Borrowings
      class ReturnBook
        def initialize(book_repository:, borrowing_repository:)
          @book_repository = book_repository
          @borrowing_repository = borrowing_repository
        end

        def call(borrowing_id:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          borrowing = @borrowing_repository.find(borrowing_id)
          raise Domain::Errors::NotFoundError, 'Borrowing not found' unless borrowing
          raise Domain::Errors::ValidationError, 'Book already returned' unless borrowing.active?

          book = @book_repository.find(borrowing.book_id)
          raise Domain::Errors::NotFoundError, 'Book not found' unless book

          borrowing.return!
          book.return!

          @book_repository.save(book)
          result = @borrowing_repository.save(borrowing)
          CacheService.clear_books_cache
          result
        end
      end
    end
  end
end

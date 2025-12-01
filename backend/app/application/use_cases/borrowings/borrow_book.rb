module Application
  module UseCases
    module Borrowings
      class BorrowBook
        LOAN_PERIOD_DAYS = 14

        def initialize(book_repository:, borrowing_repository:)
          @book_repository = book_repository
          @borrowing_repository = borrowing_repository
        end

        def call(book_id:, current_user:)
          book = @book_repository.find(book_id)
          raise Domain::Errors::NotFoundError, 'Book not found' unless book
          raise Domain::Errors::BookNotAvailableError unless book.available?

          existing = @borrowing_repository.find_active_by_user_and_book(
            user_id: current_user.id,
            book_id: book_id
          )
          raise Domain::Errors::AlreadyBorrowedError if existing

          borrowing = Domain::Entities::Borrowing.new(
            user_id: current_user.id,
            book_id: book_id,
            borrowed_at: Time.current,
            due_date: LOAN_PERIOD_DAYS.days.from_now
          )

          book.borrow!
          @book_repository.save(book)
          result = @borrowing_repository.save(borrowing)
          CacheService.clear_books_cache
          result
        end
      end
    end
  end
end

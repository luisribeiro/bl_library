module Application
  module UseCases
    module Books
      class UpdateBook
        def initialize(book_repository:)
          @book_repository = book_repository
        end

        def call(id:, params:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          existing_book = @book_repository.find(id)
          raise Domain::Errors::NotFoundError, 'Book not found' unless existing_book

          copies_diff = (params[:total_copies] || existing_book.total_copies) - existing_book.total_copies
          new_available = existing_book.available_copies + copies_diff
          new_available = 0 if new_available.negative?

          book = Domain::Entities::Book.new(
            id: existing_book.id,
            title: params[:title] || existing_book.title,
            author: params[:author] || existing_book.author,
            genre: params[:genre] || existing_book.genre,
            isbn: params[:isbn] || existing_book.isbn.to_s,
            total_copies: params[:total_copies] || existing_book.total_copies,
            available_copies: new_available
          )

          result = @book_repository.save(book)
          CacheService.clear_books_cache
          result
        end
      end
    end
  end
end

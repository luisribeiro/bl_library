module Application
  module UseCases
    module Books
      class GetBook
        def initialize(book_repository:)
          @book_repository = book_repository
        end

        def call(id:)
          book = @book_repository.find(id)
          raise Domain::Errors::NotFoundError, 'Book not found' unless book

          book
        end
      end
    end
  end
end

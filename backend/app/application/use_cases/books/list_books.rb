module Application
  module UseCases
    module Books
      class ListBooks
        def initialize(book_repository:)
          @book_repository = book_repository
        end

        def call(query: nil, page: 1, per_page: 20)
          if query.present?
            @book_repository.search(query: query, page: page, per_page: per_page)
          else
            @book_repository.all(page: page, per_page: per_page)
          end
        end
      end
    end
  end
end

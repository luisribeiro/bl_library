module Infrastructure
  module Repositories
    class BookRepository < Application::Ports::BookRepositoryPort
      def find(id)
        CacheService.fetch(CacheService.book_detail_key(id), expires_in: CacheService::BOOKS_DETAIL_TTL) do
          record = ::Book.find_by(id: id)
          next nil unless record

          to_entity(record)
        end
      end

      def find_by_isbn(isbn)
        record = ::Book.find_by(isbn: isbn)
        return nil unless record

        to_entity(record)
      end

      def search(query:, page: 1, per_page: 20)
        cache_key = CacheService.books_search_key(query: query, page: page, per_page: per_page)

        CacheService.fetch(cache_key, expires_in: CacheService::BOOKS_LIST_TTL) do
          records = ::Book.search_by(query).order(:title).page(page).per(per_page)

          {
            books: records.map { |r| to_entity(r) },
            total: records.total_count,
            page: records.current_page,
            per_page: records.limit_value,
            total_pages: records.total_pages
          }
        end
      end

      def save(book_entity)
        record = book_entity.id ? ::Book.find(book_entity.id) : ::Book.new
        record.assign_attributes(
          title: book_entity.title,
          author: book_entity.author,
          genre: book_entity.genre,
          isbn: book_entity.isbn.to_s,
          total_copies: book_entity.total_copies,
          available_copies: book_entity.available_copies
        )
        record.save!
        to_entity(record)
      end

      def delete(id)
        ::Book.destroy(id)
      end

      def all(page: 1, per_page: 20)
        cache_key = CacheService.books_list_key(page: page, per_page: per_page)

        CacheService.fetch(cache_key, expires_in: CacheService::BOOKS_LIST_TTL) do
          records = ::Book.order(:title).page(page).per(per_page)

          {
            books: records.map { |r| to_entity(r) },
            total: records.total_count,
            page: records.current_page,
            per_page: records.limit_value,
            total_pages: records.total_pages
          }
        end
      end

      delegate :count, to: :'::Book'

      private

      def to_entity(record)
        Domain::Entities::Book.new(
          id: record.id,
          title: record.title,
          author: record.author,
          genre: record.genre,
          isbn: record.isbn,
          total_copies: record.total_copies,
          available_copies: record.available_copies
        )
      end
    end
  end
end

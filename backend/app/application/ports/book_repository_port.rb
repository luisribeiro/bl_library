module Application
  module Ports
    class BookRepositoryPort
      def find(id)
        raise NotImplementedError
      end

      def find_by_isbn(isbn)
        raise NotImplementedError
      end

      def search(query:, page:, per_page:)
        raise NotImplementedError
      end

      def save(book)
        raise NotImplementedError
      end

      def delete(id)
        raise NotImplementedError
      end

      def all(page:, per_page:)
        raise NotImplementedError
      end

      def count
        raise NotImplementedError
      end
    end
  end
end

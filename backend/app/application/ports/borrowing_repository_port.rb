module Application
  module Ports
    class BorrowingRepositoryPort
      def find(id)
        raise NotImplementedError
      end

      def find_active_by_user_and_book(user_id:, book_id:)
        raise NotImplementedError
      end

      def save(borrowing)
        raise NotImplementedError
      end

      def active_count
        raise NotImplementedError
      end

      def due_today_count
        raise NotImplementedError
      end

      def overdue_count
        raise NotImplementedError
      end

      def user_borrowings(user_id:, status:, page:, per_page:)
        raise NotImplementedError
      end

      def all_borrowings(status:, page:, per_page:)
        raise NotImplementedError
      end

      def active_borrowings?(user_id:)
        raise NotImplementedError
      end
    end
  end
end

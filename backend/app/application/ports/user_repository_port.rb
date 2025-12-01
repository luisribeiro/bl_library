module Application
  module Ports
    class UserRepositoryPort
      def find(id)
        raise NotImplementedError
      end

      def find_by_email(email)
        raise NotImplementedError
      end

      def save(user)
        raise NotImplementedError
      end

      def members_with_overdue_books
        raise NotImplementedError
      end

      def all(page:, per_page:, role: nil)
        raise NotImplementedError
      end

      def delete(id)
        raise NotImplementedError
      end
    end
  end
end

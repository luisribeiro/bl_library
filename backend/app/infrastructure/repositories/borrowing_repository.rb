module Infrastructure
  module Repositories
    class BorrowingRepository < Application::Ports::BorrowingRepositoryPort
      def find(id)
        record = ::Borrowing.find_by(id: id)
        return nil unless record

        to_entity(record)
      end

      def find_active_by_user_and_book(user_id:, book_id:)
        record = ::Borrowing.active.find_by(user_id: user_id, book_id: book_id)
        return nil unless record

        to_entity(record)
      end

      def save(borrowing_entity)
        record = borrowing_entity.id ? ::Borrowing.find(borrowing_entity.id) : ::Borrowing.new
        record.assign_attributes(
          user_id: borrowing_entity.user_id,
          book_id: borrowing_entity.book_id,
          borrowed_at: borrowing_entity.borrowed_at,
          due_date: borrowing_entity.due_date,
          returned_at: borrowing_entity.returned_at
        )
        record.save!
        to_entity(record)
      end

      def active_count
        ::Borrowing.active.count
      end

      def due_today_count
        ::Borrowing.due_today.count
      end

      def overdue_count
        ::Borrowing.overdue.count
      end

      def user_borrowings(user_id:, status: nil, page: 1, per_page: 20)
        records = ::Borrowing.where(user_id: user_id)
        records = apply_status_filter(records, status)
        records = records.includes(:book)
                         .order(
                           Arel.sql('returned_at IS NOT NULL'),
                           Arel.sql('CASE WHEN returned_at IS NULL THEN due_date END ASC'),
                           Arel.sql('CASE WHEN returned_at IS NOT NULL THEN returned_at END DESC')
                         )
                         .page(page)
                         .per(per_page)

        {
          borrowings: records.map { |r| to_entity_with_book(r) },
          total: records.total_count,
          page: records.current_page,
          per_page: records.limit_value,
          total_pages: records.total_pages
        }
      end

      def all_borrowings(status: nil, page: 1, per_page: 20)
        records = ::Borrowing.all
        records = apply_status_filter(records, status)
        records = records.includes(:book, :user)
                         .order(
                           Arel.sql('returned_at IS NOT NULL'),
                           Arel.sql('CASE WHEN returned_at IS NULL THEN due_date END ASC'),
                           Arel.sql('CASE WHEN returned_at IS NOT NULL THEN returned_at END DESC')
                         )
                         .page(page)
                         .per(per_page)

        {
          borrowings: records.map { |r| to_entity_with_details(r) },
          total: records.total_count,
          page: records.current_page,
          per_page: records.limit_value,
          total_pages: records.total_pages
        }
      end

      def active_borrowings?(user_id:)
        ::Borrowing.active.exists?(user_id: user_id)
      end

      private

      def apply_status_filter(scope, status)
        case status&.to_s
        when 'active'
          scope.active
        when 'overdue'
          scope.overdue
        when 'returned'
          scope.where.not(returned_at: nil)
        else
          scope
        end
      end

      def to_entity(record)
        Domain::Entities::Borrowing.new(
          id: record.id,
          user_id: record.user_id,
          book_id: record.book_id,
          borrowed_at: record.borrowed_at,
          due_date: record.due_date,
          returned_at: record.returned_at
        )
      end

      def to_entity_with_book(record)
        entity = to_entity(record)
        entity.define_singleton_method(:book_title) { record.book.title }
        entity.define_singleton_method(:book_author) { record.book.author }
        entity
      end

      def to_entity_with_details(record)
        entity = to_entity_with_book(record)
        user_data = { id: record.user.id, name: record.user.name, email: record.user.email }
        entity.define_singleton_method(:user) { user_data }
        entity
      end
    end
  end
end

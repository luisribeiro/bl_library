module Infrastructure
  module Repositories
    class UserRepository < Application::Ports::UserRepositoryPort
      def find(id)
        record = ::User.find_by(id: id)
        return nil unless record

        to_entity(record)
      end

      def find_by_email(email)
        record = ::User.find_by(email: email)
        return nil unless record

        to_entity(record)
      end

      def save(user_entity)
        record = user_entity.id ? ::User.find(user_entity.id) : ::User.new
        record.assign_attributes(
          email: user_entity.email,
          name: user_entity.name,
          role: user_entity.role.to_s
        )
        record.save!
        to_entity(record)
      end

      def members_with_overdue_books
        ::User.member
              .joins(:borrowings)
              .where(borrowings: { returned_at: nil })
              .where(borrowings: { due_date: ...Time.current })
              .distinct
              .map { |r| to_entity(r) }
      end

      def all(page: 1, per_page: 20, role: nil)
        records = ::User.order(:name)
        records = records.where(role: role) if role.present?
        records = records.page(page).per(per_page)

        {
          users: records.map { |r| to_entity(r) },
          total: records.total_count,
          page: records.current_page,
          per_page: records.limit_value,
          total_pages: records.total_pages
        }
      end

      def delete(id)
        ::User.destroy(id)
      end

      private

      def to_entity(record)
        Domain::Entities::User.new(
          id: record.id,
          email: record.email,
          name: record.name,
          role: record.role
        )
      end
    end
  end
end

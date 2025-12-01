module Domain
  module Entities
    class Borrowing
      attr_reader :id, :user_id, :book_id, :borrowed_at, :due_date
      attr_accessor :returned_at

      def initialize(attributes = {})
        @id = attributes[:id]
        @user_id = attributes[:user_id]
        @book_id = attributes[:book_id]
        @borrowed_at = attributes[:borrowed_at] || Time.current
        @due_date = attributes[:due_date] || ValueObjects::DueDate.from_now.to_datetime
        @returned_at = attributes[:returned_at]
      end

      def active?
        returned_at.nil?
      end

      def overdue?
        active? && due_date < Time.current
      end

      def return!
        @returned_at = Time.current
      end
    end
  end
end

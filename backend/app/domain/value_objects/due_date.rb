module Domain
  module ValueObjects
    class DueDate
      LOAN_PERIOD_DAYS = 14

      attr_reader :value

      def initialize(value = nil)
        @value = value || LOAN_PERIOD_DAYS.days.from_now
      end

      def self.from_now
        new(LOAN_PERIOD_DAYS.days.from_now)
      end

      def overdue?
        value < Time.current
      end

      def due_today?
        value.to_date == Time.current.to_date
      end

      def days_remaining
        return 0 if overdue?

        (value.to_date - Time.current.to_date).to_i
      end

      def to_datetime
        value
      end

      def ==(other)
        return false unless other.is_a?(DueDate)

        value == other.value
      end
    end
  end
end

# frozen_string_literal: true

module Domain
  module ValueObjects
    class TaskStatus
      VALID_STATUSES = %w[todo doing done].freeze

      attr_reader :value

      def initialize(value)
        raise ArgumentError, "Invalid status: #{value}" unless VALID_STATUSES.include?(value.to_s)

        @value = value.to_s
      end

      def todo?
        value == 'todo'
      end

      def doing?
        value == 'doing'
      end

      def done?
        value == 'done'
      end

      def to_s
        value
      end

      def ==(other)
        return false unless other.is_a?(self.class)

        value == other.value
      end

      def eql?(other)
        self == other
      end

      delegate :hash, to: :value
    end
  end
end

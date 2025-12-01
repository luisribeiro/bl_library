module Domain
  module ValueObjects
    class Isbn
      attr_reader :value

      def initialize(value)
        @value = value&.to_s&.gsub(/[-\s]/, '')
      end

      def valid?
        return false if value.blank?

        value.match?(/\A\d{10}(\d{3})?\z/)
      end

      delegate :to_s, to: :value

      def ==(other)
        return false unless other.is_a?(Isbn)

        value == other.value
      end
    end
  end
end

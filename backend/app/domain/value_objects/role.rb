module Domain
  module ValueObjects
    class Role
      MEMBER = 'member'.freeze
      LIBRARIAN = 'librarian'.freeze

      VALID_ROLES = [MEMBER, LIBRARIAN].freeze

      attr_reader :value

      def initialize(value)
        @value = value.to_s
      end

      def librarian?
        value == LIBRARIAN
      end

      def member?
        value == MEMBER
      end

      def valid?
        VALID_ROLES.include?(value)
      end

      def to_s
        value
      end

      def ==(other)
        return false unless other.is_a?(Role)

        value == other.value
      end
    end
  end
end

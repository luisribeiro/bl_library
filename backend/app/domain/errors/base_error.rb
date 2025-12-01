module Domain
  module Errors
    class BaseError < StandardError
      attr_reader :code

      def initialize(message = nil, code: nil)
        @code = code
        super(message)
      end
    end
  end
end

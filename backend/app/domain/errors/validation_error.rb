module Domain
  module Errors
    class ValidationError < BaseError
      attr_reader :errors

      def initialize(message = 'Validation failed', errors: [])
        @errors = errors
        super(message, code: :validation_error)
      end
    end
  end
end

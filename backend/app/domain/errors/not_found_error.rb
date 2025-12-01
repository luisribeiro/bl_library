module Domain
  module Errors
    class NotFoundError < BaseError
      def initialize(message = 'Resource not found')
        super(message, code: :not_found)
      end
    end
  end
end

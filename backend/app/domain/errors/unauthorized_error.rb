module Domain
  module Errors
    class UnauthorizedError < BaseError
      def initialize(message = 'You are not authorized to perform this action')
        super(message, code: :unauthorized)
      end
    end
  end
end

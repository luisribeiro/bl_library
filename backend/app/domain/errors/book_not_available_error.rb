module Domain
  module Errors
    class BookNotAvailableError < BaseError
      def initialize(message = 'Book is not available for borrowing')
        super(message, code: :book_not_available)
      end
    end
  end
end

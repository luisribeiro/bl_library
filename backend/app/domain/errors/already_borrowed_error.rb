module Domain
  module Errors
    class AlreadyBorrowedError < BaseError
      def initialize(message = 'User has already borrowed this book')
        super(message, code: :already_borrowed)
      end
    end
  end
end

module Domain
  module Errors
    class UserHasActiveBorrowingsError < BaseError
      def initialize(message = 'Cannot delete user with active borrowings', code: :user_has_active_borrowings)
        super
      end
    end
  end
end

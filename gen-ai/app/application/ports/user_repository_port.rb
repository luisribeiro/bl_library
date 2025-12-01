# frozen_string_literal: true

module Application
  module Ports
    class UserRepositoryPort
      def find_by_id(id)
        raise NotImplementedError
      end

      def find_by(conditions)
        raise NotImplementedError
      end

      def find_by_email(email)
        raise NotImplementedError
      end

      def create(attributes)
        raise NotImplementedError
      end
    end
  end
end

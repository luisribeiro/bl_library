# frozen_string_literal: true

module Application
  module Ports
    class TaskRepositoryPort
      def find_by_id(id)
        raise NotImplementedError
      end

      def find_by(conditions)
        raise NotImplementedError
      end

      def find_by_user_id(user_id)
        raise NotImplementedError
      end

      def create(attributes)
        raise NotImplementedError
      end

      def update(id, attributes)
        raise NotImplementedError
      end

      def delete(id)
        raise NotImplementedError
      end
    end
  end
end

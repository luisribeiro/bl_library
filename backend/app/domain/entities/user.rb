module Domain
  module Entities
    class User
      attr_reader :id, :email, :name, :role

      def initialize(attributes = {})
        @id = attributes[:id]
        @email = attributes[:email]
        @name = attributes[:name]
        @role = ValueObjects::Role.new(attributes[:role])
      end

      delegate :librarian?, to: :role

      delegate :member?, to: :role
    end
  end
end

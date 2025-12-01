# frozen_string_literal: true

module Domain
  module Entities
    class User
      attr_reader :id, :name, :email

      def initialize(id:, name:, email:)
        @id = id
        @name = name
        @email = email
      end

      def valid?
        name.present? && email.present? && email.match?(/\A[\w+\-.]+@[a-z\d-]+(\.[a-z\d-]+)*\.[a-z]+\z/i)
      end
    end
  end
end

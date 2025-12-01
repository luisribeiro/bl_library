# frozen_string_literal: true

module Infrastructure
  module Adapters
    module Repositories
      class UserRepository < Application::Ports::UserRepositoryPort
        def find_by_id(id)
          user = User.find_by(id: id)
          return nil unless user

          to_domain_entity(user)
        end

        def find_by(conditions)
          if conditions.key?(:id)
            find_by_id(conditions[:id])
          elsif conditions.key?(:email)
            find_by_email(conditions[:email])
          end
        end

        def find_by_email(email)
          user = User.find_by(email: email)
          return nil unless user

          to_domain_entity(user)
        end

        def create(attributes)
          user = User.new(attributes)
          user.skip_confirmation! if user.respond_to?(:skip_confirmation!)
          user.save!
          to_domain_entity(user)
        end

        private

        def to_domain_entity(user)
          Domain::Entities::User.new(
            id: user.id,
            name: user.name,
            email: user.email
          )
        end
      end
    end
  end
end

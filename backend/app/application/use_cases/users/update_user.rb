module Application
  module UseCases
    module Users
      class UpdateUser
        def initialize(user_repository:)
          @user_repository = user_repository
        end

        def call(id:, params:, current_user:)
          raise Domain::Errors::UnauthorizedError unless current_user.librarian?

          existing_user = @user_repository.find(id)
          raise Domain::Errors::NotFoundError, 'User not found' unless existing_user

          role = if params[:role]
                   Domain::ValueObjects::Role.new(params[:role])
                 else
                   existing_user.role
                 end

          user = Domain::Entities::User.new(
            id: existing_user.id,
            email: params[:email] || existing_user.email,
            name: params[:name] || existing_user.name,
            role: role
          )

          @user_repository.save(user)
        end
      end
    end
  end
end

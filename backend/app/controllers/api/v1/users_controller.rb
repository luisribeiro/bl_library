module Api
  module V1
    class UsersController < BaseController
      before_action :ensure_librarian

      def index
        use_case = Application::UseCases::Users::ListUsers.new(user_repository: user_repository)
        result = use_case.call(current_user: current_user_entity, **pagination_params, role: params[:role])
        render json: serialize_users(result)
      end

      def show
        use_case = Application::UseCases::Users::GetUser.new(user_repository: user_repository)
        user = use_case.call(id: params[:id], current_user: current_user_entity)
        render json: { data: UserSerializer.new(user).serializable_hash[:data][:attributes] }
      end

      def update
        use_case = Application::UseCases::Users::UpdateUser.new(user_repository: user_repository)
        user = use_case.call(id: params[:id], params: user_params, current_user: current_user_entity)
        render json: { data: UserSerializer.new(user).serializable_hash[:data][:attributes] }
      end

      def destroy
        use_case = Application::UseCases::Users::DeleteUser.new(
          user_repository: user_repository,
          borrowing_repository: borrowing_repository
        )
        use_case.call(id: params[:id], current_user: current_user_entity)
        head :no_content
      end

      private

      def ensure_librarian
        raise Domain::Errors::UnauthorizedError unless current_user_entity.librarian?
      end

      def user_params
        params.expect(user: %i[email name role])
      end

      def serialize_users(result)
        {
          data: result[:users].map { |u| UserSerializer.new(u).serializable_hash[:data][:attributes] },
          meta: {
            total: result[:total],
            page: result[:page],
            per_page: result[:per_page],
            total_pages: result[:total_pages]
          }
        }
      end
    end
  end
end

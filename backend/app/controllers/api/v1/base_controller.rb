module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_user!

      rescue_from Domain::Errors::BaseError, with: :render_domain_error
      rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
      rescue_from ActiveRecord::RecordInvalid, with: :render_validation_error

      protected

      def current_user_entity
        @current_user_entity ||= Domain::Entities::User.new(
          id: current_user.id,
          email: current_user.email,
          name: current_user.name,
          role: current_user.role
        )
      end

      def book_repository
        @book_repository ||= Infrastructure::Repositories::BookRepository.new
      end

      def borrowing_repository
        @borrowing_repository ||= Infrastructure::Repositories::BorrowingRepository.new
      end

      def user_repository
        @user_repository ||= Infrastructure::Repositories::UserRepository.new
      end

      def pagination_params
        {
          page: (params[:page] || 1).to_i,
          per_page: [(params[:per_page] || 20).to_i, 100].min
        }
      end

      private

      def render_domain_error(error)
        status = case error.code
                 when :unauthorized then :forbidden
                 when :not_found then :not_found
                 when :book_not_available, :already_borrowed, :validation_error,
                      :user_has_active_borrowings then :unprocessable_entity
                 else :bad_request
                 end

        render json: { error: error.message, code: error.code }, status: status
      end

      def render_not_found
        render json: { error: 'Resource not found', code: 'not_found' }, status: :not_found
      end

      def render_validation_error(error)
        render json: {
          error: 'Validation failed',
          code: 'validation_error',
          details: error.record.errors.full_messages
        }, status: :unprocessable_content
      end

      def serialize_collection(items, serializer, meta = {})
        {
          data: items.map { |item| serializer.new(item).serializable_hash[:data][:attributes] },
          meta: meta
        }
      end
    end
  end
end

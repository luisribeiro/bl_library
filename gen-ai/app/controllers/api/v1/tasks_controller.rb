# frozen_string_literal: true

module API
  module V1
    class TasksController < ApplicationController
      before_action :authenticate_user!

      def index
        use_case = Application::UseCases::Tasks::ListTasks.new(
          task_repository: Infrastructure::Adapters::Repositories::TaskRepository.new
        )
        tasks = use_case.call(user_id: current_user.id)
        render json: tasks.map { |task| task_to_json(task) }, status: :ok
      end

      def show
        repository = Infrastructure::Adapters::Repositories::TaskRepository.new
        task = repository.find_by(id: params[:id])
        if task&.belongs_to_user?(current_user.id)
          render json: task_to_json(task), status: :ok
        else
          render json: { error: 'Task not found' }, status: :not_found
        end
      end

      def create
        use_case = Application::UseCases::Tasks::CreateTask.new(
          task_repository: Infrastructure::Adapters::Repositories::TaskRepository.new
        )
        task = use_case.call(**create_params)
        render json: task_to_json(task), status: :created
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unprocessable_content
      end

      def update
        use_case = build_update_use_case
        task = use_case.call(task_id: params[:id], user_id: current_user.id, attributes: task_params.except(:id))
        render json: task_to_json(task), status: :ok
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Task not found' }, status: :not_found
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unauthorized
      end

      def destroy
        use_case = Application::UseCases::Tasks::DeleteTask.new(
          task_repository: Infrastructure::Adapters::Repositories::TaskRepository.new
        )
        use_case.call(task_id: params[:id], user_id: current_user.id)
        head :no_content
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Task not found' }, status: :not_found
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unauthorized
      end

      private

      def task_params
        params.require(:task).permit(:title, :description, :status, :due_date)
      end

      def create_params
        {
          user_id: current_user.id,
          title: task_params[:title],
          description: task_params[:description],
          status: task_params[:status] || 'todo',
          due_date: task_params[:due_date]
        }
      end

      def build_update_use_case
        Application::UseCases::Tasks::UpdateTask.new(
          task_repository: Infrastructure::Adapters::Repositories::TaskRepository.new
        )
      end

      def task_to_json(task)
        {
          id: task.id,
          title: task.title,
          description: task.description,
          status: task.status.to_s,
          due_date: task.due_date,
          user_id: task.user_id
        }
      end
    end
  end
end

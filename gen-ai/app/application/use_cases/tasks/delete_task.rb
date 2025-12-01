# frozen_string_literal: true

module Application
  module UseCases
    module Tasks
      class DeleteTask
        def initialize(task_repository:)
          @task_repository = task_repository
        end

        def call(task_id:, user_id:)
          task = @task_repository.find_by(id: task_id)
          raise ActiveRecord::RecordNotFound, 'Task not found' unless task
          raise ArgumentError, 'Unauthorized' unless task.belongs_to_user?(user_id)

          @task_repository.delete(task_id)
        end
      end
    end
  end
end

# frozen_string_literal: true

module Application
  module UseCases
    module Tasks
      class CreateTask
        def initialize(task_repository:)
          @task_repository = task_repository
        end

        def call(user_id:, title:, description:, status:, due_date:)
          task = build_task_entity(
            user_id: user_id, title: title, description: description, status: status, due_date: due_date
          )
          raise ArgumentError, 'Invalid task' unless task.valid?

          create_task_in_repository(user_id: user_id, title: title, description: description, status: status,
                                    due_date: due_date)
        end

        private

        def create_task_in_repository(user_id:, title:, description:, status:, due_date:)
          @task_repository.create(
            user_id: user_id,
            title: title,
            description: description,
            status: status,
            due_date: due_date
          )
        end

        def build_task_entity(user_id:, title:, description:, status:, due_date:)
          Domain::Entities::Task.new(
            id: nil,
            title: title,
            description: description,
            status: status,
            due_date: due_date,
            user_id: user_id
          )
        end
      end
    end
  end
end

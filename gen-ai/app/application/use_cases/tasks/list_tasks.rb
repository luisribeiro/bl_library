# frozen_string_literal: true

module Application
  module UseCases
    module Tasks
      class ListTasks
        def initialize(task_repository:)
          @task_repository = task_repository
        end

        def call(user_id:)
          @task_repository.find_by(user_id: user_id)
        end
      end
    end
  end
end

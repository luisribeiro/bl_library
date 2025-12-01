# frozen_string_literal: true

module Infrastructure
  module Adapters
    module Repositories
      class TaskRepository < Application::Ports::TaskRepositoryPort
        def find_by_id(id)
          task = Task.find_by(id: id)
          return nil unless task

          to_domain_entity(task)
        end

        def find_by(conditions)
          if conditions.key?(:id)
            find_by_id(conditions[:id])
          elsif conditions.key?(:user_id)
            find_by_user_id(conditions[:user_id])
          end
        end

        def find_by_user_id(user_id)
          Task.where(user_id: user_id).map { |task| to_domain_entity(task) }
        end

        def create(attributes)
          task = Task.create!(attributes)
          to_domain_entity(task)
        end

        def update(id, attributes)
          task = Task.find(id)
          task.update!(attributes)
          to_domain_entity(task)
        end

        def delete(id)
          Task.destroy(id)
        end

        private

        def to_domain_entity(task)
          Domain::Entities::Task.new(
            id: task.id,
            title: task.title,
            description: task.description,
            status: task.status,
            due_date: task.due_date,
            user_id: task.user_id
          )
        end
      end
    end
  end
end

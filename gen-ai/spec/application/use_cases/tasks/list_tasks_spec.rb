# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Application::UseCases::Tasks::ListTasks do
  let(:task_repository) { instance_double(Infrastructure::Adapters::Repositories::TaskRepository) }
  let(:use_case) { described_class.new(task_repository: task_repository) }
  let(:user) { create(:user) }

  describe '#call' do
    it 'returns tasks for user' do
      tasks = [
        Domain::Entities::Task.new(
          id: 1,
          title: 'Task 1',
          description: 'Description 1',
          status: 'todo',
          due_date: Time.zone.today,
          user_id: user.id
        )
      ]

      allow(task_repository).to receive(:find_by).with(user_id: user.id).and_return(tasks)

      result = use_case.call(user_id: user.id)

      expect(result).to eq(tasks)
      expect(task_repository).to have_received(:find_by).with(user_id: user.id)
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Application::UseCases::Tasks::CreateTask do
  let(:task_repository) { instance_double(Infrastructure::Adapters::Repositories::TaskRepository) }
  let(:use_case) { described_class.new(task_repository: task_repository) }
  let(:user) { create(:user) }

  describe '#call' do
    context 'with valid attributes' do
      let(:task_entity) do
        Domain::Entities::Task.new(
          id: 1,
          title: 'Test Task',
          description: 'Test Description',
          status: 'todo',
          due_date: Time.zone.today,
          user_id: user.id
        )
      end

      it 'creates a task successfully' do
        allow(task_repository).to receive(:create).and_return(task_entity)

        result = use_case.call(
          user_id: user.id,
          title: 'Test Task',
          description: 'Test Description',
          status: 'todo',
          due_date: Time.zone.today
        )

        expect(result).to eq(task_entity)
        expect(task_repository).to have_received(:create)
      end
    end

    context 'with invalid attributes' do
      it 'raises ArgumentError for invalid task' do
        expect do
          use_case.call(
            user_id: user.id,
            title: '',
            description: 'Test Description',
            status: 'todo',
            due_date: Time.zone.today
          )
        end.to raise_error(ArgumentError, 'Invalid task')
      end
    end
  end
end

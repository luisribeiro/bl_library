# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Application::UseCases::Tasks::UpdateTask do
  let(:task_repository) { instance_double(Infrastructure::Adapters::Repositories::TaskRepository) }
  let(:use_case) { described_class.new(task_repository: task_repository) }
  let(:user) { create(:user) }
  let(:task) do
    Domain::Entities::Task.new(
      id: 1,
      title: 'Test Task',
      description: 'Test Description',
      status: 'todo',
      due_date: Time.zone.today,
      user_id: user.id
    )
  end

  describe '#call' do
    context 'with valid task and user' do
      it 'updates a task successfully' do
        allow(task_repository).to receive(:find_by).with(id: 1).and_return(task)
        allow(task_repository).to receive(:update).and_return(task)

        result = use_case.call(
          task_id: 1,
          user_id: user.id,
          attributes: { title: 'Updated Task' }
        )

        expect(result).to eq(task)
        expect(task_repository).to have_received(:update)
      end
    end

    context 'when task not found' do
      it 'raises ActiveRecord::RecordNotFound' do
        allow(task_repository).to receive(:find_by).with(id: 999).and_return(nil)

        expect do
          use_case.call(
            task_id: 999,
            user_id: user.id,
            attributes: { title: 'Updated Task' }
          )
        end.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'when user is not authorized' do
      it 'raises ArgumentError' do
        allow(task_repository).to receive(:find_by).with(id: 1).and_return(task)

        expect do
          use_case.call(
            task_id: 1,
            user_id: 999,
            attributes: { title: 'Updated Task' }
          )
        end.to raise_error(ArgumentError, 'Unauthorized')
      end
    end
  end
end

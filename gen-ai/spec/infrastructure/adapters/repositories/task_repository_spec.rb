# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Infrastructure::Adapters::Repositories::TaskRepository do
  let(:repository) { described_class.new }
  let(:user) { create(:user) }

  describe '#create' do
    it 'creates a task and returns domain entity' do
      task = repository.create(
        user_id: user.id,
        title: 'Test Task',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today
      )

      expect(task).to be_a(Domain::Entities::Task)
      expect(task.title).to eq('Test Task')
    end
  end

  describe '#find_by_id' do
    it 'returns domain entity when task exists' do
      task_record = create(:task, user: user)
      task = repository.find_by_id(task_record.id)

      expect(task).to be_a(Domain::Entities::Task)
      expect(task.id).to eq(task_record.id)
    end

    it 'returns nil when task does not exist' do
      task = repository.find_by_id(999)
      expect(task).to be_nil
    end
  end

  describe '#find_by_user_id' do
    it 'returns all tasks for user' do
      create(:task, user: user)
      create(:task, user: user)
      other_user = create(:user)
      create(:task, user: other_user)

      tasks = repository.find_by_user_id(user.id)

      expect(tasks.length).to eq(2)
      expect(tasks.all? { |t| t.is_a?(Domain::Entities::Task) }).to be true
    end
  end

  describe '#update' do
    it 'updates task and returns domain entity' do
      task_record = create(:task, user: user)
      updated_task = repository.update(task_record.id, title: 'Updated Title')

      expect(updated_task.title).to eq('Updated Title')
    end
  end

  describe '#delete' do
    it 'deletes a task' do
      task_record = create(:task, user: user)
      repository.delete(task_record.id)

      expect(Task.find_by(id: task_record.id)).to be_nil
    end
  end
end

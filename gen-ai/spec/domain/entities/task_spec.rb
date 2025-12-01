# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Domain::Entities::Task do
  describe 'initialization' do
    it 'creates a valid task entity' do
      task = described_class.new(
        id: 1,
        title: 'Test Task',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today,
        user_id: 1
      )
      expect(task.title).to eq('Test Task')
      expect(task.status.value).to eq('todo')
    end
  end

  describe 'valid?' do
    it 'returns true for valid task' do
      task = described_class.new(
        id: 1,
        title: 'Test Task',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today,
        user_id: 1
      )
      expect(task.valid?).to be true
    end

    it 'returns false for invalid task' do
      task = described_class.new(
        id: 1,
        title: '',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today,
        user_id: 1
      )
      expect(task.valid?).to be false
    end
  end

  describe 'belongs_to_user?' do
    it 'returns true when task belongs to user' do
      task = described_class.new(
        id: 1,
        title: 'Test Task',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today,
        user_id: 1
      )
      expect(task.belongs_to_user?(1)).to be true
    end

    it 'returns false when task does not belong to user' do
      task = described_class.new(
        id: 1,
        title: 'Test Task',
        description: 'Test Description',
        status: 'todo',
        due_date: Time.zone.today,
        user_id: 1
      )
      expect(task.belongs_to_user?(2)).to be false
    end
  end
end

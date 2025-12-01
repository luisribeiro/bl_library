# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Task, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:status) }
    it { is_expected.to validate_presence_of(:due_date) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'enum' do
    it 'has correct enum values' do
      task = create(:task)
      expect(task.status).to eq('todo')
      task.doing!
      expect(task.status).to eq('doing')
      task.done!
      expect(task.status).to eq('done')
    end

    it 'stores enum as string in database' do
      task = create(:task, status: 'doing')
      db_status = described_class.find(task.id).read_attribute(:status)
      expect(db_status).to eq('doing')
    end
  end

  describe 'creation' do
    it 'creates a valid task' do
      task = build(:task)
      expect(task).to be_valid
    end
  end
end

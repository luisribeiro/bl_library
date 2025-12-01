# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Domain::ValueObjects::TaskStatus do
  describe 'initialization' do
    it 'creates a valid status' do
      status = described_class.new('todo')
      expect(status.value).to eq('todo')
    end

    it 'raises error for invalid status' do
      expect { described_class.new('invalid') }.to raise_error(ArgumentError)
    end
  end

  describe 'predicate methods' do
    it 'returns true for todo?' do
      status = described_class.new('todo')
      expect(status.todo?).to be true
      expect(status.doing?).to be false
      expect(status.done?).to be false
    end

    it 'returns true for doing?' do
      status = described_class.new('doing')
      expect(status.doing?).to be true
      expect(status.todo?).to be false
      expect(status.done?).to be false
    end

    it 'returns true for done?' do
      status = described_class.new('done')
      expect(status.done?).to be true
      expect(status.todo?).to be false
      expect(status.doing?).to be false
    end
  end

  describe 'equality' do
    it 'compares two statuses correctly' do
      status1 = described_class.new('todo')
      status2 = described_class.new('todo')
      expect(status1).to eq(status2)
    end
  end
end

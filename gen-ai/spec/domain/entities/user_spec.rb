# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Domain::Entities::User do
  describe 'initialization' do
    it 'creates a valid user entity' do
      user = described_class.new(
        id: 1,
        name: 'John Doe',
        email: 'john@example.com'
      )
      expect(user.name).to eq('John Doe')
      expect(user.email).to eq('john@example.com')
    end
  end

  describe 'valid?' do
    it 'returns true for valid user' do
      user = described_class.new(
        id: 1,
        name: 'John Doe',
        email: 'john@example.com'
      )
      expect(user.valid?).to be true
    end

    it 'returns false for invalid email' do
      user = described_class.new(
        id: 1,
        name: 'John Doe',
        email: 'invalid-email'
      )
      expect(user.valid?).to be false
    end

    it 'returns false for missing name' do
      user = described_class.new(
        id: 1,
        name: '',
        email: 'john@example.com'
      )
      expect(user.valid?).to be false
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Infrastructure::Adapters::Repositories::UserRepository do
  let(:repository) { described_class.new }

  describe '#create' do
    it 'creates a user and returns domain entity' do
      user = repository.create(
        name: 'John Doe',
        email: 'john@example.com',
        password: 'password123',
        password_confirmation: 'password123'
      )

      expect(user).to be_a(Domain::Entities::User)
      expect(user.name).to eq('John Doe')
    end
  end

  describe '#find_by_id' do
    it 'returns domain entity when user exists' do
      user_record = create(:user)
      user = repository.find_by_id(user_record.id)

      expect(user).to be_a(Domain::Entities::User)
      expect(user.id).to eq(user_record.id)
    end

    it 'returns nil when user does not exist' do
      user = repository.find_by_id(999)
      expect(user).to be_nil
    end
  end

  describe '#find_by_email' do
    it 'returns domain entity when user exists' do
      create(:user, email: 'test@example.com')
      user = repository.find_by_email('test@example.com')

      expect(user).to be_a(Domain::Entities::User)
      expect(user.email).to eq('test@example.com')
    end

    it 'returns nil when user does not exist' do
      user = repository.find_by_email('nonexistent@example.com')
      expect(user).to be_nil
    end
  end
end

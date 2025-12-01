# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }

    it 'validates uniqueness of email scoped to provider' do
      create(:user, email: 'test@example.com', provider: 'email')
      user = build(:user, email: 'test@example.com', provider: 'email')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('has already been taken')
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:tasks).dependent(:destroy) }
  end

  describe 'creation' do
    it 'creates a valid user' do
      user = build(:user)
      expect(user).to be_valid
    end

    it 'requires password on creation' do
      user = build(:user, password: nil)
      expect(user).not_to be_valid
    end
  end
end

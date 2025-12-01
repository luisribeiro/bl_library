require 'rails_helper'

RSpec.describe User do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:role) }

    it 'validates uniqueness of email' do
      create(:user, email: 'test@hogwarts.edu')
      user = build(:user, email: 'test@hogwarts.edu')
      expect(user).not_to be_valid
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:borrowings).dependent(:destroy) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:role).with_values(member: 0, librarian: 1) }
  end

  describe 'roles' do
    it 'creates a member by default' do
      user = create(:user)
      expect(user).to be_member
    end

    it 'can create a librarian' do
      user = create(:user, :librarian)
      expect(user).to be_librarian
    end
  end
end

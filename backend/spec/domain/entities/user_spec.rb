require 'rails_helper'

RSpec.describe Domain::Entities::User do
  describe '#librarian?' do
    it 'returns true for librarian role' do
      user = described_class.new(role: 'librarian')
      expect(user).to be_librarian
    end

    it 'returns false for member role' do
      user = described_class.new(role: 'member')
      expect(user).not_to be_librarian
    end
  end

  describe '#member?' do
    it 'returns true for member role' do
      user = described_class.new(role: 'member')
      expect(user).to be_member
    end

    it 'returns false for librarian role' do
      user = described_class.new(role: 'librarian')
      expect(user).not_to be_member
    end
  end
end

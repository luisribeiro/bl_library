require 'rails_helper'

RSpec.describe Borrowing do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:borrowed_at) }
    it { is_expected.to validate_presence_of(:due_date) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:book) }
  end

  describe 'scopes' do
    describe '.active' do
      it 'returns borrowings without returned_at' do
        active = create(:borrowing, returned_at: nil)
        create(:borrowing, :returned)

        expect(described_class.active).to contain_exactly(active)
      end
    end

    describe '.overdue' do
      it 'returns active borrowings past due date' do
        overdue = create(:borrowing, :overdue)
        create(:borrowing)

        expect(described_class.overdue).to contain_exactly(overdue)
      end
    end

    describe '.due_today' do
      it 'returns borrowings due today' do
        due_today = create(:borrowing, :due_today)
        create(:borrowing)

        expect(described_class.due_today).to contain_exactly(due_today)
      end
    end
  end

  describe '#active?' do
    it 'returns true when returned_at is nil' do
      borrowing = build(:borrowing, returned_at: nil)
      expect(borrowing).to be_active
    end

    it 'returns false when returned_at is set' do
      borrowing = build(:borrowing, :returned)
      expect(borrowing).not_to be_active
    end
  end

  describe '#overdue?' do
    it 'returns true when active and past due date' do
      borrowing = build(:borrowing, :overdue)
      expect(borrowing).to be_overdue
    end

    it 'returns false when returned' do
      borrowing = build(:borrowing, :overdue, returned_at: Time.current)
      expect(borrowing).not_to be_overdue
    end
  end
end

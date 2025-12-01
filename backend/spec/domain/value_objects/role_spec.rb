require 'rails_helper'

RSpec.describe Domain::ValueObjects::Role do
  describe '#initialize' do
    context 'when value is a string' do
      subject(:role) { described_class.new('member') }

      it 'stores the value as string' do
        expect(role.value).to eq('member')
      end
    end

    context 'when value is a symbol' do
      subject(:role) { described_class.new(:librarian) }

      it 'converts to string' do
        expect(role.value).to eq('librarian')
      end
    end
  end

  describe '#librarian?' do
    context 'when role is librarian' do
      subject(:role) { described_class.new('librarian') }

      it 'returns true' do
        expect(role).to be_librarian
      end
    end

    context 'when role is member' do
      subject(:role) { described_class.new('member') }

      it 'returns false' do
        expect(role).not_to be_librarian
      end
    end

    context 'when role is invalid' do
      subject(:role) { described_class.new('admin') }

      it 'returns false' do
        expect(role).not_to be_librarian
      end
    end
  end

  describe '#member?' do
    context 'when role is member' do
      subject(:role) { described_class.new('member') }

      it 'returns true' do
        expect(role).to be_member
      end
    end

    context 'when role is librarian' do
      subject(:role) { described_class.new('librarian') }

      it 'returns false' do
        expect(role).not_to be_member
      end
    end

    context 'when role is invalid' do
      subject(:role) { described_class.new('admin') }

      it 'returns false' do
        expect(role).not_to be_member
      end
    end
  end

  describe '#valid?' do
    context 'when role is member' do
      subject(:role) { described_class.new('member') }

      it 'returns true' do
        expect(role).to be_valid
      end
    end

    context 'when role is librarian' do
      subject(:role) { described_class.new('librarian') }

      it 'returns true' do
        expect(role).to be_valid
      end
    end

    context 'when role is invalid' do
      subject(:role) { described_class.new('admin') }

      it 'returns false' do
        expect(role).not_to be_valid
      end
    end

    context 'when role is empty' do
      subject(:role) { described_class.new('') }

      it 'returns false' do
        expect(role).not_to be_valid
      end
    end

    context 'when role is nil' do
      subject(:role) { described_class.new(nil) }

      it 'returns false' do
        expect(role).not_to be_valid
      end
    end
  end

  describe '#to_s' do
    subject(:role) { described_class.new('librarian') }

    it 'returns the value as string' do
      expect(role.to_s).to eq('librarian')
    end
  end

  describe '#==' do
    context 'when comparing with another Role with same value' do
      it 'returns true' do
        role1 = described_class.new('member')
        role2 = described_class.new('member')
        expect(role1).to eq(role2)
      end
    end

    context 'when comparing with another Role with different value' do
      it 'returns false' do
        role1 = described_class.new('member')
        role2 = described_class.new('librarian')
        expect(role1).not_to eq(role2)
      end
    end

    context 'when comparing with a non-Role object' do
      subject(:role) { described_class.new('member') }

      it 'returns false' do
        expect(role).not_to eq('member')
      end
    end

    context 'when comparing with nil' do
      subject(:role) { described_class.new('member') }

      it 'returns false' do
        expect(role).not_to be_nil
      end
    end

    context 'when comparing symbol and string initialized roles' do
      it 'returns true for same effective value' do
        role1 = described_class.new(:member)
        role2 = described_class.new('member')
        expect(role1).to eq(role2)
      end
    end
  end

  describe 'constants' do
    describe 'MEMBER' do
      it 'equals member' do
        expect(described_class::MEMBER).to eq('member')
      end
    end

    describe 'LIBRARIAN' do
      it 'equals librarian' do
        expect(described_class::LIBRARIAN).to eq('librarian')
      end
    end

    describe 'VALID_ROLES' do
      it 'contains member and librarian' do
        expect(described_class::VALID_ROLES).to contain_exactly('member', 'librarian')
      end
    end
  end
end

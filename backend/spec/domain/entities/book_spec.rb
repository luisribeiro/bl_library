require 'rails_helper'

RSpec.describe Domain::Entities::Book do
  describe '#available?' do
    it 'returns true when available_copies is positive' do
      book = described_class.new(available_copies: 2)
      expect(book).to be_available
    end

    it 'returns false when available_copies is zero' do
      book = described_class.new(available_copies: 0)
      expect(book).not_to be_available
    end
  end

  describe '#borrow!' do
    it 'decreases available_copies by 1' do
      book = described_class.new(available_copies: 2)
      book.borrow!
      expect(book.available_copies).to eq(1)
    end

    it 'raises error when no copies available' do
      book = described_class.new(available_copies: 0)
      expect { book.borrow! }.to raise_error(Domain::Errors::BookNotAvailableError)
    end
  end

  describe '#return!' do
    it 'increases available_copies by 1' do
      book = described_class.new(total_copies: 5, available_copies: 3)
      book.return!
      expect(book.available_copies).to eq(4)
    end

    it 'does not exceed total_copies' do
      book = described_class.new(total_copies: 5, available_copies: 5)
      book.return!
      expect(book.available_copies).to eq(5)
    end
  end
end

require 'rails_helper'

RSpec.describe Domain::ValueObjects::Isbn do
  describe '#initialize' do
    context 'when value contains dashes' do
      subject(:isbn) { described_class.new('978-0-545-85056-8') }

      it 'removes dashes from the value' do
        expect(isbn.value).to eq('9780545850568')
      end
    end

    context 'when value contains spaces' do
      subject(:isbn) { described_class.new('978 0 545 85056 8') }

      it 'removes spaces from the value' do
        expect(isbn.value).to eq('9780545850568')
      end
    end

    context 'when value is nil' do
      subject(:isbn) { described_class.new(nil) }

      it 'sets value to nil' do
        expect(isbn.value).to be_nil
      end
    end

    context 'when value is a number' do
      subject(:isbn) { described_class.new(9_780_545_850_568) }

      it 'converts to string' do
        expect(isbn.value).to eq('9780545850568')
      end
    end
  end

  describe '#valid?' do
    context 'with valid ISBN-10' do
      subject(:isbn) { described_class.new('0545850568') }

      it 'returns true' do
        expect(isbn).to be_valid
      end
    end

    context 'with valid ISBN-13' do
      subject(:isbn) { described_class.new('9780545850568') }

      it 'returns true' do
        expect(isbn).to be_valid
      end
    end

    context 'with ISBN containing dashes' do
      subject(:isbn) { described_class.new('978-0-545-85056-8') }

      it 'returns true after cleaning' do
        expect(isbn).to be_valid
      end
    end

    context 'with ISBN containing spaces' do
      subject(:isbn) { described_class.new('978 0545 850568') }

      it 'returns true after cleaning' do
        expect(isbn).to be_valid
      end
    end

    context 'with invalid ISBN (too short)' do
      subject(:isbn) { described_class.new('12345') }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end

    context 'with invalid ISBN (too long)' do
      subject(:isbn) { described_class.new('12345678901234') }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end

    context 'with ISBN containing letters' do
      subject(:isbn) { described_class.new('978054585ABC8') }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end

    context 'when value is nil' do
      subject(:isbn) { described_class.new(nil) }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end

    context 'when value is blank' do
      subject(:isbn) { described_class.new('') }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end

    context 'when value contains only dashes and spaces' do
      subject(:isbn) { described_class.new('--- ---') }

      it 'returns false' do
        expect(isbn).not_to be_valid
      end
    end
  end

  describe '#to_s' do
    context 'with valid ISBN' do
      subject(:isbn) { described_class.new('978-0-545-85056-8') }

      it 'returns the cleaned ISBN value' do
        expect(isbn.to_s).to eq('9780545850568')
      end
    end
  end

  describe '#==' do
    context 'when comparing with another Isbn with same value' do
      it 'returns true' do
        isbn1 = described_class.new('9780545850568')
        isbn2 = described_class.new('978-0-545-85056-8')
        expect(isbn1).to eq(isbn2)
      end
    end

    context 'when comparing with another Isbn with different value' do
      it 'returns false' do
        isbn1 = described_class.new('9780545850568')
        isbn2 = described_class.new('0545850568')
        expect(isbn1).not_to eq(isbn2)
      end
    end

    context 'when comparing with a non-Isbn object' do
      subject(:isbn) { described_class.new('9780545850568') }

      it 'returns false' do
        expect(isbn).not_to eq('9780545850568')
      end
    end

    context 'when comparing with nil' do
      subject(:isbn) { described_class.new('9780545850568') }

      it 'returns false' do
        expect(isbn).not_to be_nil
      end
    end
  end

  describe '#value' do
    subject(:isbn) { described_class.new('978-0-545-85056-8') }

    it 'returns the cleaned value' do
      expect(isbn.value).to eq('9780545850568')
    end
  end
end

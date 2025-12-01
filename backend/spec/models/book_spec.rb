require 'rails_helper'

RSpec.describe Book do
  describe 'validations' do
    subject { build(:book) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:author) }
    it { is_expected.to validate_presence_of(:genre) }
    it { is_expected.to validate_presence_of(:isbn) }

    it 'validates uniqueness of isbn' do
      create(:book, isbn: '978ABCD12345')
      book = build(:book, isbn: '978ABCD12345')
      expect(book).not_to be_valid
    end

    it { is_expected.to validate_numericality_of(:total_copies).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:available_copies).is_greater_than_or_equal_to(0) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:borrowings).dependent(:destroy) }
  end

  describe 'scopes' do
    describe '.available' do
      it 'returns books with available copies' do
        available_book = create(:book, available_copies: 2)
        create(:book, :unavailable)

        expect(described_class.available).to contain_exactly(available_book)
      end
    end

    describe '.search_by' do
      let!(:book1) { create(:book, title: 'Hogwarts: A History') }
      let!(:book2) { create(:book, author: 'Bathilda Bagshot') }
      let!(:book3) { create(:book, genre: 'Defense Against the Dark Arts') }

      it 'searches by title' do
        expect(described_class.search_by('Hogwarts')).to include(book1)
      end

      it 'searches by author' do
        expect(described_class.search_by('Bagshot')).to include(book2)
      end

      it 'searches by genre' do
        expect(described_class.search_by('Defense')).to include(book3)
      end
    end
  end
end

require 'rails_helper'

RSpec.describe Infrastructure::Repositories::BookRepository do
  subject(:repository) { described_class.new }

  describe '#find' do
    context 'when book exists' do
      let(:book_record) { create(:book) }

      before do
        allow(Rails.cache).to receive(:fetch).and_yield
      end

      it 'returns the book entity' do
        result = repository.find(book_record.id)

        expect(result).to be_a(Domain::Entities::Book)
        expect(result.id).to eq(book_record.id)
        expect(result.title).to eq(book_record.title)
        expect(result.author).to eq(book_record.author)
        expect(result.genre).to eq(book_record.genre)
        expect(result.isbn.to_s).to eq(book_record.isbn)
      end
    end

    context 'when book does not exist' do
      before do
        allow(Rails.cache).to receive(:fetch).and_yield
      end

      it 'returns nil' do
        result = repository.find(0)

        expect(result).to be_nil
      end
    end
  end

  describe '#find_by_isbn' do
    context 'when book with isbn exists' do
      let!(:book_record) { create(:book, isbn: '9780545853033') }

      it 'returns the book entity' do
        result = repository.find_by_isbn('9780545853033')

        expect(result).to be_a(Domain::Entities::Book)
        expect(result.isbn.to_s).to eq('9780545853033')
      end
    end

    context 'when book with isbn does not exist' do
      it 'returns nil' do
        result = repository.find_by_isbn('0000000000000')

        expect(result).to be_nil
      end
    end
  end

  describe '#search' do
    before do
      allow(Rails.cache).to receive(:fetch).and_yield
    end

    context 'when books match the query' do
      before do
        create(:book, title: 'Harry Potter')
        create(:book, title: 'Lord of the Rings')
        create(:book, author: 'Harry Author')
      end

      it 'returns matching books with pagination' do
        result = repository.search(query: 'Harry', page: 1, per_page: 20)

        expect(result[:books].size).to eq(2)
        expect(result[:books]).to all(be_a(Domain::Entities::Book))
        expect(result).to include(
          total: 2,
          page: 1,
          per_page: 20,
          total_pages: 1
        )
      end
    end

    context 'when no books match the query' do
      before do
        create(:book, title: 'Something Else')
      end

      it 'returns empty result' do
        result = repository.search(query: 'Nonexistent', page: 1, per_page: 20)

        expect(result[:books]).to be_empty
        expect(result[:total]).to eq(0)
      end
    end
  end

  describe '#save' do
    context 'when creating a new book' do
      let(:book_entity) do
        Domain::Entities::Book.new(
          title: 'New Book',
          author: 'New Author',
          genre: 'Fiction',
          isbn: '9781234567890',
          total_copies: 3,
          available_copies: 3
        )
      end

      it 'creates the book and returns entity with id' do
        result = repository.save(book_entity)

        expect(result).to be_a(Domain::Entities::Book)
        expect(result.id).to be_present
        expect(result.title).to eq('New Book')
        expect(result.author).to eq('New Author')
      end

      it 'persists the book to database' do
        expect { repository.save(book_entity) }.to change(Book, :count).by(1)
      end
    end

    context 'when updating an existing book' do
      let!(:existing_book) { create(:book, title: 'Old Title') }
      let(:book_entity) do
        Domain::Entities::Book.new(
          id: existing_book.id,
          title: 'Updated Title',
          author: existing_book.author,
          genre: existing_book.genre,
          isbn: existing_book.isbn,
          total_copies: existing_book.total_copies,
          available_copies: existing_book.available_copies
        )
      end

      it 'updates the book and returns updated entity' do
        result = repository.save(book_entity)

        expect(result.title).to eq('Updated Title')
      end

      it 'does not create a new record' do
        expect { repository.save(book_entity) }.not_to change(Book, :count)
      end
    end
  end

  describe '#delete' do
    let!(:book_record) { create(:book) }

    it 'removes the book from database' do
      expect { repository.delete(book_record.id) }.to change(Book, :count).by(-1)
    end
  end

  describe '#all' do
    before do
      allow(Rails.cache).to receive(:fetch).and_yield
      create_list(:book, 3)
    end

    it 'returns all books with pagination' do
      result = repository.all(page: 1, per_page: 20)

      expect(result[:books].size).to eq(3)
      expect(result[:books]).to all(be_a(Domain::Entities::Book))
      expect(result).to include(
        total: 3,
        page: 1,
        per_page: 20
      )
    end

    context 'with pagination' do
      before do
        create_list(:book, 5)
      end

      it 'respects per_page limit' do
        result = repository.all(page: 1, per_page: 2)

        expect(result[:books].size).to eq(2)
        expect(result[:total]).to eq(8)
        expect(result[:total_pages]).to eq(4)
      end
    end
  end

  describe '#count' do
    before do
      create_list(:book, 5)
    end

    it 'returns the total number of books' do
      expect(repository.count).to eq(5)
    end
  end
end

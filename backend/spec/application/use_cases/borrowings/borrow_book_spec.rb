require 'rails_helper'

RSpec.describe Application::UseCases::Borrowings::BorrowBook do
  subject(:use_case) do
    described_class.new(
      book_repository: book_repository,
      borrowing_repository: borrowing_repository
    )
  end

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }
  let(:borrowing_repository) { instance_double(Application::Ports::BorrowingRepositoryPort) }
  let(:current_user) { instance_double(Domain::Entities::User, id: 1) }

  describe '#call' do
    let(:book_id) { 10 }

    context 'when book is available' do
      let(:book) { instance_double(Domain::Entities::Book, available?: true) }
      let(:saved_borrowing) do
        instance_double(
          Domain::Entities::Borrowing,
          user_id: 1,
          book_id: 10,
          active?: true
        )
      end

      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(book)
        allow(borrowing_repository).to receive(:find_active_by_user_and_book)
          .with(user_id: 1, book_id: book_id).and_return(nil)
        allow(book).to receive(:borrow!)
        allow(book_repository).to receive(:save).with(book)
        allow(borrowing_repository).to receive(:save).and_return(saved_borrowing)
        allow(CacheService).to receive(:clear_books_cache)
      end

      it 'creates a borrowing' do
        result = use_case.call(book_id: book_id, current_user: current_user)

        expect(result.user_id).to eq(1)
        expect(result.book_id).to eq(10)
        expect(result).to be_active
      end

      it 'borrows the book' do
        use_case.call(book_id: book_id, current_user: current_user)

        expect(book).to have_received(:borrow!)
      end

      it 'saves the book' do
        use_case.call(book_id: book_id, current_user: current_user)

        expect(book_repository).to have_received(:save).with(book)
      end

      it 'saves the borrowing' do
        use_case.call(book_id: book_id, current_user: current_user)

        expect(borrowing_repository).to have_received(:save)
      end

      it 'clears the books cache' do
        use_case.call(book_id: book_id, current_user: current_user)

        expect(CacheService).to have_received(:clear_books_cache)
      end
    end

    context 'when book is not found' do
      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(nil)
        allow(CacheService).to receive(:clear_books_cache)
      end

      it 'raises NotFoundError' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::NotFoundError, 'Book not found')
      end

      it 'does not clear the books cache' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::NotFoundError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end

    context 'when book is not available' do
      let(:book) { instance_double(Domain::Entities::Book, available?: false) }

      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(book)
        allow(CacheService).to receive(:clear_books_cache)
      end

      it 'raises BookNotAvailableError' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::BookNotAvailableError)
      end

      it 'does not clear the books cache' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::BookNotAvailableError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end

    context 'when user already borrowed the book' do
      let(:book) { instance_double(Domain::Entities::Book, available?: true) }
      let(:existing_borrowing) { instance_double(Domain::Entities::Borrowing) }

      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(book)
        allow(borrowing_repository).to receive(:find_active_by_user_and_book)
          .with(user_id: 1, book_id: book_id).and_return(existing_borrowing)
        allow(CacheService).to receive(:clear_books_cache)
      end

      it 'raises AlreadyBorrowedError' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::AlreadyBorrowedError)
      end

      it 'does not clear the books cache' do
        expect { use_case.call(book_id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::AlreadyBorrowedError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end
  end
end

require 'rails_helper'

RSpec.describe Application::UseCases::Borrowings::ReturnBook do
  subject(:use_case) do
    described_class.new(
      book_repository: book_repository,
      borrowing_repository: borrowing_repository
    )
  end

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }
  let(:borrowing_repository) { instance_double(Application::Ports::BorrowingRepositoryPort) }

  describe '#call' do
    let(:borrowing_id) { 1 }

    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }

      context 'when borrowing exists and is active' do
        let(:borrowing) { instance_double(Domain::Entities::Borrowing, book_id: 10, active?: true) }
        let(:book) { instance_double(Domain::Entities::Book) }
        let(:returned_borrowing) { instance_double(Domain::Entities::Borrowing) }

        before do
          allow(borrowing_repository).to receive(:find).with(borrowing_id).and_return(borrowing)
          allow(book_repository).to receive(:find).with(10).and_return(book)
          allow(borrowing).to receive(:return!)
          allow(book).to receive(:return!)
          allow(book_repository).to receive(:save).with(book)
          allow(borrowing_repository).to receive(:save).with(borrowing).and_return(returned_borrowing)
          allow(CacheService).to receive(:clear_books_cache)
        end

        it 'returns the borrowing' do
          result = use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(result).to eq(returned_borrowing)
        end

        it 'marks the borrowing as returned' do
          use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(borrowing).to have_received(:return!)
        end

        it 'returns the book copy' do
          use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(book).to have_received(:return!)
        end

        it 'saves the book' do
          use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(book_repository).to have_received(:save).with(book)
        end

        it 'saves the borrowing' do
          use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(borrowing_repository).to have_received(:save).with(borrowing)
        end

        it 'clears the books cache' do
          use_case.call(borrowing_id: borrowing_id, current_user: current_user)

          expect(CacheService).to have_received(:clear_books_cache)
        end
      end

      context 'when borrowing does not exist' do
        before do
          allow(borrowing_repository).to receive(:find).with(borrowing_id).and_return(nil)
          allow(CacheService).to receive(:clear_books_cache)
        end

        it 'raises NotFoundError' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError, 'Borrowing not found')
        end

        it 'does not clear the books cache' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError)

          expect(CacheService).not_to have_received(:clear_books_cache)
        end
      end

      context 'when borrowing is already returned' do
        let(:borrowing) { instance_double(Domain::Entities::Borrowing, active?: false) }

        before do
          allow(borrowing_repository).to receive(:find).with(borrowing_id).and_return(borrowing)
          allow(CacheService).to receive(:clear_books_cache)
        end

        it 'raises ValidationError' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::ValidationError, 'Book already returned')
        end

        it 'does not clear the books cache' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::ValidationError)

          expect(CacheService).not_to have_received(:clear_books_cache)
        end
      end

      context 'when book does not exist' do
        let(:borrowing) { instance_double(Domain::Entities::Borrowing, book_id: 10, active?: true) }

        before do
          allow(borrowing_repository).to receive(:find).with(borrowing_id).and_return(borrowing)
          allow(book_repository).to receive(:find).with(10).and_return(nil)
          allow(CacheService).to receive(:clear_books_cache)
        end

        it 'raises NotFoundError' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError, 'Book not found')
        end

        it 'does not clear the books cache' do
          expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError)

          expect(CacheService).not_to have_received(:clear_books_cache)
        end
      end
    end

    context 'when user is not librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      before do
        allow(CacheService).to receive(:clear_books_cache)
      end

      it 'raises UnauthorizedError' do
        expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end

      it 'does not clear the books cache' do
        expect { use_case.call(borrowing_id: borrowing_id, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end
  end
end

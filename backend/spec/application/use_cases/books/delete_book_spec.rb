require 'rails_helper'

RSpec.describe Application::UseCases::Books::DeleteBook do
  subject(:use_case) { described_class.new(book_repository: book_repository) }

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }

  before do
    allow(CacheService).to receive(:clear_books_cache)
  end

  describe '#call' do
    let(:book_id) { 1 }

    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }

      context 'when book exists' do
        let(:book) { instance_double(Domain::Entities::Book) }

        before do
          allow(book_repository).to receive(:find).with(book_id).and_return(book)
          allow(book_repository).to receive(:delete).with(book_id)
        end

        it 'deletes the book' do
          use_case.call(id: book_id, current_user: current_user)

          expect(book_repository).to have_received(:delete).with(book_id)
        end

        it 'clears the books cache' do
          use_case.call(id: book_id, current_user: current_user)

          expect(CacheService).to have_received(:clear_books_cache)
        end
      end

      context 'when book does not exist' do
        before do
          allow(book_repository).to receive(:find).with(book_id).and_return(nil)
        end

        it 'raises NotFoundError' do
          expect { use_case.call(id: book_id, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError, 'Book not found')

          expect(CacheService).not_to have_received(:clear_books_cache)
        end
      end
    end

    context 'when user is not librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      it 'raises UnauthorizedError' do
        expect { use_case.call(id: book_id, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end
  end
end

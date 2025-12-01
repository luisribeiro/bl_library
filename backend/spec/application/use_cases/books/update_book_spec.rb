require 'rails_helper'

RSpec.describe Application::UseCases::Books::UpdateBook do
  subject(:use_case) { described_class.new(book_repository: book_repository) }

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }
  let(:isbn_value_object) { instance_double(Domain::ValueObjects::Isbn, to_s: '9780545850001') }

  before do
    allow(CacheService).to receive(:clear_books_cache)
  end

  describe '#call' do
    let(:book_id) { 1 }

    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }

      context 'when book exists' do
        let(:existing_book) do
          instance_double(
            Domain::Entities::Book,
            id: 1,
            title: 'Old Title',
            author: 'Old Author',
            genre: 'Fantasy',
            isbn: isbn_value_object,
            total_copies: 5,
            available_copies: 3
          )
        end
        let(:updated_book) do
          instance_double(
            Domain::Entities::Book,
            id: 1,
            title: 'New Title',
            author: 'New Author',
            genre: 'Fantasy',
            total_copies: 5,
            available_copies: 3
          )
        end
        let(:params) { { title: 'New Title', author: 'New Author' } }

        before do
          allow(book_repository).to receive(:find).with(book_id).and_return(existing_book)
          allow(book_repository).to receive(:save).and_return(updated_book)
        end

        it 'returns the updated book' do
          result = use_case.call(id: book_id, params: params, current_user: current_user)

          expect(result.title).to eq('New Title')
          expect(result.author).to eq('New Author')
        end

        it 'saves the book' do
          use_case.call(id: book_id, params: params, current_user: current_user)

          expect(book_repository).to have_received(:save)
        end

        it 'clears the books cache' do
          use_case.call(id: book_id, params: params, current_user: current_user)

          expect(CacheService).to have_received(:clear_books_cache)
        end
      end

      context 'when updating total_copies increases count' do
        let(:existing_book) do
          instance_double(
            Domain::Entities::Book,
            id: 1,
            title: 'Title',
            author: 'Author',
            genre: 'Fantasy',
            isbn: isbn_value_object,
            total_copies: 5,
            available_copies: 3
          )
        end
        let(:params) { { total_copies: 8 } }

        before do
          allow(book_repository).to receive(:find).with(book_id).and_return(existing_book)
          allow(book_repository).to receive(:save) do |book|
            book
          end
        end

        it 'adjusts available copies accordingly' do
          use_case.call(id: book_id, params: params, current_user: current_user)

          expect(book_repository).to have_received(:save) do |book|
            expect(book.available_copies).to eq(6)
          end
        end
      end

      context 'when book does not exist' do
        before do
          allow(book_repository).to receive(:find).with(book_id).and_return(nil)
        end

        it 'raises NotFoundError' do
          expect { use_case.call(id: book_id, params: {}, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError, 'Book not found')
        end

        it 'does not clear the books cache' do
          expect { use_case.call(id: book_id, params: {}, current_user: current_user) }
            .to raise_error(Domain::Errors::NotFoundError)

          expect(CacheService).not_to have_received(:clear_books_cache)
        end
      end
    end

    context 'when user is not librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      it 'raises UnauthorizedError' do
        expect { use_case.call(id: book_id, params: {}, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end

      it 'does not clear the books cache' do
        expect { use_case.call(id: book_id, params: {}, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end
  end
end

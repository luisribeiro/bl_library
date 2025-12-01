require 'rails_helper'

RSpec.describe Application::UseCases::Books::CreateBook do
  subject(:use_case) { described_class.new(book_repository: book_repository) }

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }

  before do
    allow(CacheService).to receive(:clear_books_cache)
  end

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:params) do
        {
          title: 'Fantastic Beasts',
          author: 'Newt Scamander',
          genre: 'Magizoology',
          isbn: '9780545850001',
          total_copies: 3
        }
      end
      let(:saved_book) do
        instance_double(
          Domain::Entities::Book,
          title: 'Fantastic Beasts',
          author: 'Newt Scamander',
          available_copies: 3
        )
      end

      before do
        allow(book_repository).to receive(:save).and_return(saved_book)
      end

      it 'creates a book' do
        result = use_case.call(params: params, current_user: current_user)

        expect(result.title).to eq('Fantastic Beasts')
        expect(result.author).to eq('Newt Scamander')
        expect(result.available_copies).to eq(3)
      end

      it 'saves the book via repository' do
        use_case.call(params: params, current_user: current_user)

        expect(book_repository).to have_received(:save)
      end

      it 'clears the books cache' do
        use_case.call(params: params, current_user: current_user)

        expect(CacheService).to have_received(:clear_books_cache)
      end
    end

    context 'when user is member' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }
      let(:params) { { title: 'Test', author: 'Test', genre: 'Test', isbn: '1234567890' } }

      it 'raises unauthorized error' do
        expect { use_case.call(params: params, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end

      it 'does not clear the books cache' do
        expect { use_case.call(params: params, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(CacheService).not_to have_received(:clear_books_cache)
      end
    end
  end
end

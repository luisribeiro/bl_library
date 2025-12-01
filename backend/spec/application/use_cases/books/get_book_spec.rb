require 'rails_helper'

RSpec.describe Application::UseCases::Books::GetBook do
  subject(:use_case) { described_class.new(book_repository: book_repository) }

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }

  describe '#call' do
    let(:book_id) { 1 }

    context 'when book exists' do
      let(:book) do
        instance_double(
          Domain::Entities::Book,
          id: 1,
          title: 'The Hobbit',
          author: 'J.R.R. Tolkien'
        )
      end

      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(book)
      end

      it 'returns the book' do
        result = use_case.call(id: book_id)

        expect(result).to eq(book)
      end

      it 'calls the repository' do
        expect(use_case.call(id: book_id)).to eq(book)

        expect(book_repository).to have_received(:find).with(book_id)
      end
    end

    context 'when book does not exist' do
      before do
        allow(book_repository).to receive(:find).with(book_id).and_return(nil)
      end

      it 'raises NotFoundError' do
        expect { use_case.call(id: book_id) }
          .to raise_error(Domain::Errors::NotFoundError, 'Book not found')
      end
    end
  end
end

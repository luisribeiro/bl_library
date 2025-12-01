require 'rails_helper'

RSpec.describe Application::UseCases::Books::ListBooks do
  subject(:use_case) { described_class.new(book_repository: book_repository) }

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }

  describe '#call' do
    let(:books_result) do
      {
        books: [
          instance_double(Domain::Entities::Book, title: 'Book 1'),
          instance_double(Domain::Entities::Book, title: 'Book 2')
        ],
        total_count: 2
      }
    end

    context 'when no query is provided' do
      before do
        allow(book_repository).to receive(:all)
          .with(page: 1, per_page: 20)
          .and_return(books_result)
      end

      it 'returns all books' do
        result = use_case.call

        expect(result).to eq(books_result)
      end

      it 'calls repository all method' do
        use_case.call

        expect(book_repository).to have_received(:all).with(page: 1, per_page: 20)
      end
    end

    context 'when query is provided' do
      let(:query) { 'Tolkien' }

      before do
        allow(book_repository).to receive(:search)
          .with(query: query, page: 1, per_page: 20)
          .and_return(books_result)
      end

      it 'returns searched books' do
        result = use_case.call(query: query)

        expect(result).to eq(books_result)
      end

      it 'calls repository search method' do
        use_case.call(query: query)

        expect(book_repository).to have_received(:search)
          .with(query: query, page: 1, per_page: 20)
      end
    end

    context 'with custom pagination' do
      let(:page) { 2 }
      let(:per_page) { 10 }

      before do
        allow(book_repository).to receive(:all)
          .with(page: page, per_page: per_page)
          .and_return(books_result)
      end

      it 'passes pagination parameters' do
        use_case.call(page: page, per_page: per_page)

        expect(book_repository).to have_received(:all)
          .with(page: page, per_page: per_page)
      end
    end

    context 'when query is empty string' do
      before do
        allow(book_repository).to receive(:all)
          .with(page: 1, per_page: 20)
          .and_return(books_result)
      end

      it 'treats empty query as no query' do
        use_case.call(query: '')

        expect(book_repository).to have_received(:all).with(page: 1, per_page: 20)
      end
    end
  end
end

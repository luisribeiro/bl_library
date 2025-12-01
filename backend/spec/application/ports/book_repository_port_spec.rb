require 'rails_helper'

RSpec.describe Application::Ports::BookRepositoryPort do
  describe 'without implementation' do
    subject(:port) { described_class.new }

    describe '#find' do
      it 'raises NotImplementedError' do
        expect { port.find(1) }.to raise_error(NotImplementedError)
      end
    end

    describe '#find_by_isbn' do
      it 'raises NotImplementedError' do
        expect { port.find_by_isbn('9780545850568') }.to raise_error(NotImplementedError)
      end
    end

    describe '#search' do
      it 'raises NotImplementedError' do
        expect { port.search(query: 'test', page: 1, per_page: 10) }.to raise_error(NotImplementedError)
      end
    end

    describe '#save' do
      it 'raises NotImplementedError' do
        book = instance_double(Domain::Entities::Book)
        expect { port.save(book) }.to raise_error(NotImplementedError)
      end
    end

    describe '#delete' do
      it 'raises NotImplementedError' do
        expect { port.delete(1) }.to raise_error(NotImplementedError)
      end
    end

    describe '#all' do
      it 'raises NotImplementedError' do
        expect { port.all(page: 1, per_page: 10) }.to raise_error(NotImplementedError)
      end
    end

    describe '#count' do
      it 'raises NotImplementedError' do
        expect { port.count }.to raise_error(NotImplementedError)
      end
    end
  end

  describe 'with implementation' do
    subject(:repository) { implementation_class.new }

    let(:implementation_class) do
      Class.new(described_class) do
        def find(id)
          { id: id, title: 'Test Book' }
        end

        def find_by_isbn(isbn)
          { isbn: isbn, title: 'Test Book' }
        end

        def search(query:, page:, per_page:)
          { results: [], query: query, page: page, per_page: per_page }
        end

        def save(book)
          book
        end

        def delete(_id)
          true
        end

        def all(page:, per_page:)
          { results: [], page: page, per_page: per_page }
        end

        def count
          0
        end
      end
    end

    describe '#find' do
      it 'returns the result from implementation' do
        result = repository.find(1)
        expect(result).to eq({ id: 1, title: 'Test Book' })
      end
    end

    describe '#find_by_isbn' do
      it 'returns the result from implementation' do
        result = repository.find_by_isbn('9780545850568')
        expect(result).to eq({ isbn: '9780545850568', title: 'Test Book' })
      end
    end

    describe '#search' do
      it 'returns the result from implementation' do
        result = repository.search(query: 'fantasy', page: 1, per_page: 10)
        expect(result).to eq({ results: [], query: 'fantasy', page: 1, per_page: 10 })
      end
    end

    describe '#save' do
      it 'returns the result from implementation' do
        book = instance_double(Domain::Entities::Book)
        result = repository.save(book)
        expect(result).to eq(book)
      end
    end

    describe '#delete' do
      it 'returns the result from implementation' do
        result = repository.delete(1)
        expect(result).to be true
      end
    end

    describe '#all' do
      it 'returns the result from implementation' do
        result = repository.all(page: 1, per_page: 10)
        expect(result).to eq({ results: [], page: 1, per_page: 10 })
      end
    end

    describe '#count' do
      it 'returns the result from implementation' do
        result = repository.count
        expect(result).to eq(0)
      end
    end
  end
end

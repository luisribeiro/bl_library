require 'rails_helper'

RSpec.describe Application::Ports::BorrowingRepositoryPort do
  describe 'without implementation' do
    subject(:port) { described_class.new }

    describe '#find' do
      it 'raises NotImplementedError' do
        expect { port.find(1) }.to raise_error(NotImplementedError)
      end
    end

    describe '#find_active_by_user_and_book' do
      it 'raises NotImplementedError' do
        expect { port.find_active_by_user_and_book(user_id: 1, book_id: 1) }.to raise_error(NotImplementedError)
      end
    end

    describe '#save' do
      it 'raises NotImplementedError' do
        borrowing = instance_double(Domain::Entities::Borrowing)
        expect { port.save(borrowing) }.to raise_error(NotImplementedError)
      end
    end

    describe '#active_count' do
      it 'raises NotImplementedError' do
        expect { port.active_count }.to raise_error(NotImplementedError)
      end
    end

    describe '#due_today_count' do
      it 'raises NotImplementedError' do
        expect { port.due_today_count }.to raise_error(NotImplementedError)
      end
    end

    describe '#overdue_count' do
      it 'raises NotImplementedError' do
        expect { port.overdue_count }.to raise_error(NotImplementedError)
      end
    end

    describe '#user_borrowings' do
      it 'raises NotImplementedError' do
        expect { port.user_borrowings(user_id: 1, status: 'active', page: 1, per_page: 10) }
          .to raise_error(NotImplementedError)
      end
    end

    describe '#all_borrowings' do
      it 'raises NotImplementedError' do
        expect { port.all_borrowings(status: 'active', page: 1, per_page: 10) }
          .to raise_error(NotImplementedError)
      end
    end

    describe '#active_borrowings?' do
      it 'raises NotImplementedError' do
        expect { port.active_borrowings?(user_id: 1) }.to raise_error(NotImplementedError)
      end
    end
  end

  describe 'with implementation' do
    subject(:repository) { implementation_class.new }

    let(:implementation_class) do
      Class.new(described_class) do
        def find(id)
          { id: id, user_id: 1, book_id: 1 }
        end

        def find_active_by_user_and_book(user_id:, book_id:)
          { id: 1, user_id: user_id, book_id: book_id, status: 'active' }
        end

        def save(borrowing)
          borrowing
        end

        def active_count
          5
        end

        def due_today_count
          2
        end

        def overdue_count
          1
        end

        def user_borrowings(user_id:, status:, page:, per_page:)
          { results: [], user_id: user_id, status: status, page: page, per_page: per_page }
        end

        def all_borrowings(status:, page:, per_page:)
          { results: [], status: status, page: page, per_page: per_page }
        end

        def active_borrowings?(user_id:)
          user_id == 1
        end
      end
    end

    describe '#find' do
      it 'returns the result from implementation' do
        result = repository.find(1)
        expect(result).to eq({ id: 1, user_id: 1, book_id: 1 })
      end
    end

    describe '#find_active_by_user_and_book' do
      it 'returns the result from implementation' do
        result = repository.find_active_by_user_and_book(user_id: 1, book_id: 2)
        expect(result).to eq({ id: 1, user_id: 1, book_id: 2, status: 'active' })
      end
    end

    describe '#save' do
      it 'returns the result from implementation' do
        borrowing = instance_double(Domain::Entities::Borrowing)
        result = repository.save(borrowing)
        expect(result).to eq(borrowing)
      end
    end

    describe '#active_count' do
      it 'returns the result from implementation' do
        result = repository.active_count
        expect(result).to eq(5)
      end
    end

    describe '#due_today_count' do
      it 'returns the result from implementation' do
        result = repository.due_today_count
        expect(result).to eq(2)
      end
    end

    describe '#overdue_count' do
      it 'returns the result from implementation' do
        result = repository.overdue_count
        expect(result).to eq(1)
      end
    end

    describe '#user_borrowings' do
      it 'returns the result from implementation' do
        result = repository.user_borrowings(user_id: 1, status: 'active', page: 1, per_page: 10)
        expect(result).to eq({ results: [], user_id: 1, status: 'active', page: 1, per_page: 10 })
      end
    end

    describe '#all_borrowings' do
      it 'returns the result from implementation' do
        result = repository.all_borrowings(status: 'returned', page: 2, per_page: 20)
        expect(result).to eq({ results: [], status: 'returned', page: 2, per_page: 20 })
      end
    end

    describe '#active_borrowings?' do
      it 'returns the result from implementation' do
        result = repository.active_borrowings?(user_id: 1)
        expect(result).to be true
      end
    end
  end
end

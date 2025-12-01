require 'rails_helper'

RSpec.describe Application::Ports::UserRepositoryPort do
  describe 'without implementation' do
    subject(:port) { described_class.new }

    describe '#find' do
      it 'raises NotImplementedError' do
        expect { port.find(1) }.to raise_error(NotImplementedError)
      end
    end

    describe '#find_by_email' do
      it 'raises NotImplementedError' do
        expect { port.find_by_email('test@example.com') }.to raise_error(NotImplementedError)
      end
    end

    describe '#save' do
      it 'raises NotImplementedError' do
        user = instance_double(Domain::Entities::User)
        expect { port.save(user) }.to raise_error(NotImplementedError)
      end
    end

    describe '#members_with_overdue_books' do
      it 'raises NotImplementedError' do
        expect { port.members_with_overdue_books }.to raise_error(NotImplementedError)
      end
    end
  end

  describe 'with implementation' do
    subject(:repository) { implementation_class.new }

    let(:implementation_class) do
      Class.new(described_class) do
        def find(id)
          { id: id, email: 'user@example.com', name: 'Test User' }
        end

        def find_by_email(email)
          { id: 1, email: email, name: 'Test User' }
        end

        def save(user)
          user
        end

        def members_with_overdue_books
          []
        end
      end
    end

    describe '#find' do
      it 'returns the result from implementation' do
        result = repository.find(1)
        expect(result).to eq({ id: 1, email: 'user@example.com', name: 'Test User' })
      end
    end

    describe '#find_by_email' do
      it 'returns the result from implementation' do
        result = repository.find_by_email('harry@hogwarts.edu')
        expect(result).to eq({ id: 1, email: 'harry@hogwarts.edu', name: 'Test User' })
      end
    end

    describe '#save' do
      it 'returns the result from implementation' do
        user = instance_double(Domain::Entities::User)
        result = repository.save(user)
        expect(result).to eq(user)
      end
    end

    describe '#members_with_overdue_books' do
      it 'returns the result from implementation' do
        result = repository.members_with_overdue_books
        expect(result).to eq([])
      end
    end
  end
end

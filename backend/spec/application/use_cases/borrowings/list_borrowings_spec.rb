require 'rails_helper'

RSpec.describe Application::UseCases::Borrowings::ListBorrowings do
  subject(:use_case) { described_class.new(borrowing_repository: borrowing_repository) }

  let(:borrowing_repository) { instance_double(Application::Ports::BorrowingRepositoryPort) }

  describe '#call' do
    let(:borrowings_result) do
      {
        borrowings: [
          instance_double(Domain::Entities::Borrowing),
          instance_double(Domain::Entities::Borrowing)
        ],
        total_count: 2
      }
    end

    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, id: 1, librarian?: true) }

      before do
        allow(borrowing_repository).to receive(:all_borrowings)
          .with(status: nil, page: 1, per_page: 20)
          .and_return(borrowings_result)
      end

      it 'returns all borrowings' do
        result = use_case.call(current_user: current_user)

        expect(result).to eq(borrowings_result)
      end

      it 'calls repository all_borrowings method' do
        use_case.call(current_user: current_user)

        expect(borrowing_repository).to have_received(:all_borrowings)
          .with(status: nil, page: 1, per_page: 20)
      end

      context 'with status filter' do
        before do
          allow(borrowing_repository).to receive(:all_borrowings)
            .with(status: 'active', page: 1, per_page: 20)
            .and_return(borrowings_result)
        end

        it 'passes status to repository' do
          use_case.call(current_user: current_user, status: 'active')

          expect(borrowing_repository).to have_received(:all_borrowings)
            .with(status: 'active', page: 1, per_page: 20)
        end
      end

      context 'with custom pagination' do
        before do
          allow(borrowing_repository).to receive(:all_borrowings)
            .with(status: nil, page: 2, per_page: 10)
            .and_return(borrowings_result)
        end

        it 'passes pagination parameters' do
          use_case.call(current_user: current_user, page: 2, per_page: 10)

          expect(borrowing_repository).to have_received(:all_borrowings)
            .with(status: nil, page: 2, per_page: 10)
        end
      end
    end

    context 'when user is member' do
      let(:current_user) { instance_double(Domain::Entities::User, id: 42, librarian?: false) }

      before do
        allow(borrowing_repository).to receive(:user_borrowings)
          .with(user_id: 42, status: nil, page: 1, per_page: 20)
          .and_return(borrowings_result)
      end

      it 'returns only user borrowings' do
        result = use_case.call(current_user: current_user)

        expect(result).to eq(borrowings_result)
      end

      it 'calls repository user_borrowings method' do
        use_case.call(current_user: current_user)

        expect(borrowing_repository).to have_received(:user_borrowings)
          .with(user_id: 42, status: nil, page: 1, per_page: 20)
      end

      context 'with status filter' do
        before do
          allow(borrowing_repository).to receive(:user_borrowings)
            .with(user_id: 42, status: 'returned', page: 1, per_page: 20)
            .and_return(borrowings_result)
        end

        it 'passes status to repository' do
          use_case.call(current_user: current_user, status: 'returned')

          expect(borrowing_repository).to have_received(:user_borrowings)
            .with(user_id: 42, status: 'returned', page: 1, per_page: 20)
        end
      end
    end
  end
end

require 'rails_helper'

RSpec.describe Application::UseCases::Dashboards::LibrarianDashboard do
  subject(:use_case) do
    described_class.new(
      book_repository: book_repository,
      borrowing_repository: borrowing_repository
    )
  end

  let(:book_repository) { instance_double(Application::Ports::BookRepositoryPort) }
  let(:borrowing_repository) { instance_double(Application::Ports::BorrowingRepositoryPort) }

  before do
    allow(CacheService).to receive(:fetch).and_yield
  end

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }

      before do
        allow(book_repository).to receive(:count).and_return(100)
        allow(borrowing_repository).to receive_messages(
          active_count: 25,
          due_today_count: 5,
          overdue_count: 3
        )
      end

      it 'returns dashboard data' do
        result = use_case.call(current_user: current_user)

        expect(result).to eq(
          total_books: 100,
          total_borrowed: 25,
          due_today_count: 5,
          overdue_count: 3
        )
      end

      it 'calls book repository count' do
        use_case.call(current_user: current_user)

        expect(book_repository).to have_received(:count)
      end

      it 'calls borrowing repository active_count' do
        use_case.call(current_user: current_user)

        expect(borrowing_repository).to have_received(:active_count)
      end

      it 'calls borrowing repository due_today_count' do
        use_case.call(current_user: current_user)

        expect(borrowing_repository).to have_received(:due_today_count)
      end

      it 'calls borrowing repository overdue_count' do
        use_case.call(current_user: current_user)

        expect(borrowing_repository).to have_received(:overdue_count)
      end

      it 'uses cache service' do
        use_case.call(current_user: current_user)

        expect(CacheService).to have_received(:fetch)
          .with(CacheService.dashboard_key, expires_in: CacheService::DASHBOARD_TTL)
      end
    end

    context 'when user is not librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      it 'raises UnauthorizedError' do
        expect { use_case.call(current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end
    end
  end
end

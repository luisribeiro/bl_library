require 'rails_helper'

RSpec.describe Application::UseCases::Users::DeleteUser do
  subject(:use_case) do
    described_class.new(user_repository: user_repository, borrowing_repository: borrowing_repository)
  end

  let(:user_repository) { instance_double(Application::Ports::UserRepositoryPort) }
  let(:borrowing_repository) { instance_double(Application::Ports::BorrowingRepositoryPort) }

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:existing_user) do
        instance_double(Domain::Entities::User, id: 1, email: 'user@test.com', name: 'User')
      end

      before do
        allow(user_repository).to receive(:find).and_return(existing_user)
        allow(user_repository).to receive(:delete)
        allow(borrowing_repository).to receive(:active_borrowings?).and_return(false)
      end

      it 'deletes the user' do
        use_case.call(id: 1, current_user: current_user)

        expect(user_repository).to have_received(:delete).with(1)
      end

      it 'does not raise error' do
        expect { use_case.call(id: 1, current_user: current_user) }.not_to raise_error
      end

      it 'checks for active borrowings' do
        use_case.call(id: 1, current_user: current_user)

        expect(borrowing_repository).to have_received(:active_borrowings?).with(user_id: 1)
      end
    end

    context 'when user has active borrowings' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:existing_user) do
        instance_double(Domain::Entities::User, id: 1, email: 'user@test.com', name: 'User')
      end

      before do
        allow(user_repository).to receive_messages(find: existing_user, delete: nil)
        allow(borrowing_repository).to receive(:active_borrowings?).and_return(true)
      end

      it 'raises user has active borrowings error' do
        expect { use_case.call(id: 1, current_user: current_user) }
          .to raise_error(Domain::Errors::UserHasActiveBorrowingsError)
      end

      it 'does not delete the user' do
        expect { use_case.call(id: 1, current_user: current_user) }
          .to raise_error(Domain::Errors::UserHasActiveBorrowingsError)

        expect(user_repository).not_to have_received(:delete)
      end
    end

    context 'when user is member' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      before do
        allow(user_repository).to receive(:find)
      end

      it 'raises unauthorized error' do
        expect { use_case.call(id: 1, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end

      it 'does not call repository' do
        expect { use_case.call(id: 1, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(user_repository).not_to have_received(:find)
      end
    end

    context 'when user is not found' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }

      before do
        allow(user_repository).to receive(:find).and_return(nil)
      end

      it 'raises not found error' do
        expect { use_case.call(id: 999, current_user: current_user) }
          .to raise_error(Domain::Errors::NotFoundError, 'User not found')
      end
    end
  end
end

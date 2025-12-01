require 'rails_helper'

RSpec.describe Application::UseCases::Users::GetUser do
  subject(:use_case) { described_class.new(user_repository: user_repository) }

  let(:user_repository) { instance_double(Application::Ports::UserRepositoryPort) }

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:user) do
        instance_double(Domain::Entities::User, id: 1, email: 'user@test.com', name: 'User')
      end

      before do
        allow(user_repository).to receive(:find).and_return(user)
      end

      it 'returns the user' do
        result = use_case.call(id: 1, current_user: current_user)

        expect(result).to eq(user)
      end

      it 'calls repository with id' do
        use_case.call(id: 1, current_user: current_user)

        expect(user_repository).to have_received(:find).with(1)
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

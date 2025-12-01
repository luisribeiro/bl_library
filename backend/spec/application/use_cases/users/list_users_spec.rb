require 'rails_helper'

RSpec.describe Application::UseCases::Users::ListUsers do
  subject(:use_case) { described_class.new(user_repository: user_repository) }

  let(:user_repository) { instance_double(Application::Ports::UserRepositoryPort) }

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:result_data) do
        {
          users: [
            instance_double(Domain::Entities::User, id: 1, email: 'user1@test.com', name: 'User 1'),
            instance_double(Domain::Entities::User, id: 2, email: 'user2@test.com', name: 'User 2')
          ],
          total: 2,
          page: 1,
          per_page: 20,
          total_pages: 1
        }
      end

      before do
        allow(user_repository).to receive(:all).and_return(result_data)
      end

      it 'returns list of users' do
        result = use_case.call(current_user: current_user, page: 1, per_page: 20)

        expect(result[:users].length).to eq(2)
        expect(result[:total]).to eq(2)
      end

      it 'calls repository with pagination params' do
        use_case.call(current_user: current_user, page: 2, per_page: 10)

        expect(user_repository).to have_received(:all).with(page: 2, per_page: 10, role: nil)
      end

      it 'calls repository with role filter when provided' do
        use_case.call(current_user: current_user, page: 1, per_page: 20, role: 'member')

        expect(user_repository).to have_received(:all).with(page: 1, per_page: 20, role: 'member')
      end
    end

    context 'when user is member' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }

      before do
        allow(user_repository).to receive(:all)
      end

      it 'raises unauthorized error' do
        expect { use_case.call(current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end

      it 'does not call repository' do
        expect { use_case.call(current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)

        expect(user_repository).not_to have_received(:all)
      end
    end
  end
end

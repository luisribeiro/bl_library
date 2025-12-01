require 'rails_helper'

RSpec.describe Application::UseCases::Users::UpdateUser do
  subject(:use_case) { described_class.new(user_repository: user_repository) }

  let(:user_repository) { instance_double(Application::Ports::UserRepositoryPort) }

  describe '#call' do
    context 'when user is librarian' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:existing_user) do
        instance_double(
          Domain::Entities::User,
          id: 1,
          email: 'old@test.com',
          name: 'Old Name',
          role: instance_double(Domain::ValueObjects::Role, to_s: 'member')
        )
      end

      let(:updated_user) do
        instance_double(Domain::Entities::User, id: 1, email: 'new@test.com', name: 'New Name')
      end

      let(:params) { { email: 'new@test.com', name: 'New Name' } }

      before do
        allow(user_repository).to receive_messages(
          find: existing_user,
          save: updated_user
        )
      end

      it 'updates the user' do
        result = use_case.call(id: 1, params: params, current_user: current_user)

        expect(result).to eq(updated_user)
      end

      it 'preserves role when not provided' do
        use_case.call(id: 1, params: params, current_user: current_user)

        expect(user_repository).to have_received(:save) do |user_entity|
          expect(user_entity.role.to_s).to eq('member')
        end
      end

      it 'updates role when provided' do
        params_with_role = params.merge(role: 'librarian')

        use_case.call(id: 1, params: params_with_role, current_user: current_user)

        expect(user_repository).to have_received(:save) do |user_entity|
          expect(user_entity.role.to_s).to eq('librarian')
        end
      end

      it 'updates only provided fields' do
        partial_params = { name: 'New Name' }

        use_case.call(id: 1, params: partial_params, current_user: current_user)

        expect(user_repository).to have_received(:save) do |user_entity|
          expect(user_entity.name).to eq('New Name')
          expect(user_entity.email).to eq('old@test.com')
        end
      end
    end

    context 'when user is member' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: false) }
      let(:params) { { email: 'new@test.com' } }

      it 'raises unauthorized error' do
        expect { use_case.call(id: 1, params: params, current_user: current_user) }
          .to raise_error(Domain::Errors::UnauthorizedError)
      end
    end

    context 'when user is not found' do
      let(:current_user) { instance_double(Domain::Entities::User, librarian?: true) }
      let(:params) { { email: 'new@test.com' } }

      before do
        allow(user_repository).to receive(:find).and_return(nil)
      end

      it 'raises not found error' do
        expect { use_case.call(id: 999, params: params, current_user: current_user) }
          .to raise_error(Domain::Errors::NotFoundError, 'User not found')
      end
    end
  end
end

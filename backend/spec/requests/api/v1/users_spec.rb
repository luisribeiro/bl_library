require 'rails_helper'

RSpec.describe 'Api::V1::Users' do
  describe 'GET /api/v1/users' do
    context 'without authentication' do
      it 'returns unauthorized' do
        get '/api/v1/users', headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:member) { create(:user, :member) }

      it 'returns forbidden' do
        get '/api/v1/users', headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)

        json = response.parsed_body
        expect(json['code']).to eq('unauthorized')
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }

      before do
        create_list(:user, 3, :member)
      end

      it 'returns list of users' do
        get '/api/v1/users', headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(4)
        expect(json['meta']).to include('total', 'page', 'per_page', 'total_pages')
      end

      it 'returns paginated results' do
        get '/api/v1/users', params: { page: 1, per_page: 2 }, headers: auth_headers(librarian)

        json = response.parsed_body
        expect(json['data'].length).to eq(2)
        expect(json['meta']['page']).to eq(1)
        expect(json['meta']['per_page']).to eq(2)
      end

      it 'filters by member role' do
        create_list(:user, 2, :librarian)

        get '/api/v1/users', params: { role: 'member' }, headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(3)
        expect(json['data']).to all(include('role' => 'member'))
      end

      it 'filters by librarian role' do
        create_list(:user, 2, :librarian)

        get '/api/v1/users', params: { role: 'librarian' }, headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(3)
        expect(json['data']).to all(include('role' => 'librarian'))
      end

      it 'returns all users when role param is not provided' do
        create_list(:user, 2, :librarian)

        get '/api/v1/users', headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(6)
      end
    end
  end

  describe 'GET /api/v1/users/:id' do
    let!(:target_user) { create(:user, :member, name: 'Target User', email: 'target@test.com') }

    context 'without authentication' do
      it 'returns unauthorized' do
        get "/api/v1/users/#{target_user.id}", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:member) { create(:user, :member) }

      it 'returns forbidden' do
        get "/api/v1/users/#{target_user.id}", headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }

      it 'returns the user' do
        get "/api/v1/users/#{target_user.id}", headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['id']).to eq(target_user.id)
        expect(json['data']['name']).to eq('Target User')
        expect(json['data']['email']).to eq('target@test.com')
      end

      context 'when user does not exist' do
        it 'returns not found' do
          get '/api/v1/users/999999', headers: auth_headers(librarian)

          expect(response).to have_http_status(:not_found)

          json = response.parsed_body
          expect(json['error']).to eq('User not found')
        end
      end
    end
  end

  describe 'PATCH /api/v1/users/:id' do
    let!(:target_user) { create(:user, :member, name: 'Original Name', email: 'original@test.com') }

    let(:update_params) do
      {
        user: {
          name: 'Updated Name',
          email: 'updated@test.com'
        }
      }
    end

    context 'without authentication' do
      it 'returns unauthorized' do
        patch "/api/v1/users/#{target_user.id}",
              params: update_params.to_json,
              headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:member) { create(:user, :member) }

      it 'returns forbidden' do
        patch "/api/v1/users/#{target_user.id}",
              params: update_params.to_json,
              headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }

      it 'updates the user' do
        patch "/api/v1/users/#{target_user.id}",
              params: update_params.to_json,
              headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['name']).to eq('Updated Name')
        expect(json['data']['email']).to eq('updated@test.com')
      end

      it 'preserves role when not provided' do
        patch "/api/v1/users/#{target_user.id}",
              params: update_params.to_json,
              headers: auth_headers(librarian)

        target_user.reload
        expect(target_user.role).to eq('member')
      end

      it 'updates role when provided' do
        params_with_role = update_params.deep_dup
        params_with_role[:user][:role] = 'librarian'

        patch "/api/v1/users/#{target_user.id}",
              params: params_with_role.to_json,
              headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['role']).to eq('librarian')

        target_user.reload
        expect(target_user.role).to eq('librarian')
      end

      context 'when user does not exist' do
        it 'returns not found' do
          patch '/api/v1/users/999999',
                params: update_params.to_json,
                headers: auth_headers(librarian)

          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end

  describe 'DELETE /api/v1/users/:id' do
    let!(:target_user) { create(:user, :member) }

    context 'without authentication' do
      it 'returns unauthorized' do
        delete "/api/v1/users/#{target_user.id}", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:member) { create(:user, :member) }

      it 'returns forbidden' do
        delete "/api/v1/users/#{target_user.id}", headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with librarian user' do
      let!(:librarian) { create(:user, :librarian) }

      it 'deletes the user' do
        expect do
          delete "/api/v1/users/#{target_user.id}", headers: auth_headers(librarian)
        end.to change(User, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end

      context 'when user does not exist' do
        it 'returns not found' do
          delete '/api/v1/users/999999', headers: auth_headers(librarian)

          expect(response).to have_http_status(:not_found)
        end
      end

      context 'when user has active borrowings' do
        let!(:book) { create(:book) }
        let!(:active_borrowing) { create(:borrowing, user: target_user, book: book) }

        it 'returns unprocessable entity' do
          delete "/api/v1/users/#{target_user.id}", headers: auth_headers(librarian)

          expect(response).to have_http_status(:unprocessable_entity)

          json = response.parsed_body
          expect(json['error']).to eq('Cannot delete user with active borrowings')
          expect(json['code']).to eq('user_has_active_borrowings')
        end

        it 'does not delete the user' do
          expect do
            delete "/api/v1/users/#{target_user.id}", headers: auth_headers(librarian)
          end.not_to change(User, :count)
        end
      end
    end
  end
end

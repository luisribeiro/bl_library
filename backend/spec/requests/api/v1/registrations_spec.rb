require 'rails_helper'

RSpec.describe 'Api::V1::Registrations' do
  describe 'POST /api/v1/auth/signup' do
    let(:valid_params) do
      {
        user: {
          email: 'newuser@hogwarts.edu',
          password: 'hogwarts123',
          password_confirmation: 'hogwarts123',
          name: 'New User'
        }
      }
    end

    context 'with valid parameters' do
      it 'creates a new user' do
        expect do
          post '/api/v1/auth/signup',
               params: valid_params.to_json,
               headers: json_headers
        end.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it 'returns user data and token' do
        post '/api/v1/auth/signup',
             params: valid_params.to_json,
             headers: json_headers

        json = response.parsed_body
        expect(json['message']).to eq('Signed up successfully')
        expect(json['user']['email']).to eq('newuser@hogwarts.edu')
        expect(json['user']['name']).to eq('New User')
        expect(json['user']['role']).to eq('member')
        expect(json['token']).to be_present
      end

      it 'always creates user with member role' do
        params_with_role = valid_params.deep_dup
        params_with_role[:user][:role] = 'librarian'

        post '/api/v1/auth/signup',
             params: params_with_role.to_json,
             headers: json_headers

        expect(response).to have_http_status(:created)

        json = response.parsed_body
        expect(json['user']['role']).to eq('member')
      end
    end

    context 'with invalid parameters' do
      it 'returns error for missing email' do
        invalid_params = valid_params.deep_dup
        invalid_params[:user].delete(:email)

        post '/api/v1/auth/signup',
             params: invalid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['error']).to eq('Sign up failed')
        expect(json['errors']).to include("Email can't be blank")
      end

      it 'returns error for password mismatch' do
        invalid_params = valid_params.deep_dup
        invalid_params[:user][:password_confirmation] = 'wrongpassword'

        post '/api/v1/auth/signup',
             params: invalid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include("Password confirmation doesn't match Password")
      end

      it 'returns error for duplicate email' do
        create(:user, email: 'newuser@hogwarts.edu')

        post '/api/v1/auth/signup',
             params: valid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include('Email has already been taken')
      end

      it 'returns error for short password' do
        invalid_params = valid_params.deep_dup
        invalid_params[:user][:password] = '123'
        invalid_params[:user][:password_confirmation] = '123'

        post '/api/v1/auth/signup',
             params: invalid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include('Password is too short (minimum is 6 characters)')
      end

      it 'returns error for missing name' do
        invalid_params = valid_params.deep_dup
        invalid_params[:user].delete(:name)

        post '/api/v1/auth/signup',
             params: invalid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include("Name can't be blank")
      end
    end
  end
end

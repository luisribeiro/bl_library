require 'rails_helper'

RSpec.describe 'Api::V1::Sessions' do
  describe 'POST /api/v1/auth/login' do
    let!(:user) { create(:user, email: 'harry@hogwarts.edu', password: 'hogwarts123') }

    context 'with valid credentials' do
      it 'returns ok status' do
        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'harry@hogwarts.edu',
                 password: 'hogwarts123'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:ok)
      end

      it 'returns user data and token' do
        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'harry@hogwarts.edu',
                 password: 'hogwarts123'
               }
             }.to_json,
             headers: json_headers

        json = response.parsed_body
        expect(json['message']).to eq('Logged in successfully')
        expect(json['user']['email']).to eq('harry@hogwarts.edu')
        expect(json['token']).to be_present
      end

      it 'returns JWT in Authorization header' do
        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'harry@hogwarts.edu',
                 password: 'hogwarts123'
               }
             }.to_json,
             headers: json_headers

        expect(response.headers['Authorization']).to be_present
      end
    end

    context 'with invalid credentials' do
      it 'returns unauthorized for wrong password' do
        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'harry@hogwarts.edu',
                 password: 'wrongpassword'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end

      it 'returns unauthorized for non-existent user' do
        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'nonexistent@hogwarts.edu',
                 password: 'hogwarts123'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'DELETE /api/v1/auth/logout' do
    let!(:user) { create(:user) }

    context 'when user is logged in' do
      it 'logs out successfully' do
        delete '/api/v1/auth/logout',
               headers: auth_headers(user)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['message']).to eq('Logged out successfully')
      end
    end

    context 'when user is not logged in' do
      it 'returns unauthorized' do
        delete '/api/v1/auth/logout', headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end

require 'rails_helper'

RSpec.describe 'Api::V1::Auth' do
  describe 'POST /api/v1/auth/login' do
    let!(:user) { create(:user, email: 'harry@hogwarts.edu', password: 'hogwarts123') }

    it 'logs in user and returns JWT token' do
      post '/api/v1/auth/login',
           params: {
             user: {
               email: 'harry@hogwarts.edu',
               password: 'hogwarts123'
             }
           }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.headers['Authorization']).to be_present
    end

    it 'returns unauthorized for invalid credentials' do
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
  end
end

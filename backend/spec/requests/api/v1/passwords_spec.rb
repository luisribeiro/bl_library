require 'rails_helper'

RSpec.describe 'Api::V1::Passwords' do
  describe 'POST /api/v1/auth/password' do
    let!(:user) { create(:user, email: 'harry@hogwarts.edu') }

    context 'with valid email' do
      it 'sends reset password instructions' do
        expect do
          post '/api/v1/auth/password',
               params: { user: { email: 'harry@hogwarts.edu' } }.to_json,
               headers: json_headers
        end.to have_enqueued_job(PasswordResetEmailJob)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['message']).to eq('Reset password instructions sent to your email')
      end

      it 'enqueues PasswordResetEmailJob with user id' do
        post '/api/v1/auth/password',
             params: { user: { email: 'harry@hogwarts.edu' } }.to_json,
             headers: json_headers

        expect(PasswordResetEmailJob).to have_been_enqueued.with(user.id)
      end

      it 'generates reset password token when job is performed' do
        post '/api/v1/auth/password',
             params: { user: { email: 'harry@hogwarts.edu' } }.to_json,
             headers: json_headers

        expect do
          perform_enqueued_jobs
        end.to change { user.reload.reset_password_token }.from(nil)
      end
    end

    context 'with invalid email' do
      it 'returns error for non-existent email' do
        expect do
          post '/api/v1/auth/password',
               params: { user: { email: 'nonexistent@hogwarts.edu' } }.to_json,
               headers: json_headers
        end.not_to have_enqueued_job(PasswordResetEmailJob)

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['error']).to eq('Unable to send reset instructions')
      end

      it 'returns error for blank email' do
        expect do
          post '/api/v1/auth/password',
               params: { user: { email: '' } }.to_json,
               headers: json_headers
        end.not_to have_enqueued_job(PasswordResetEmailJob)

        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'PUT /api/v1/auth/password' do
    let!(:user) { create(:user, email: 'harry@hogwarts.edu') }
    let(:raw_token) { user.send_reset_password_instructions }

    context 'with valid reset token' do
      it 'resets the password' do
        put '/api/v1/auth/password',
            params: {
              user: {
                reset_password_token: raw_token,
                password: 'newpassword123',
                password_confirmation: 'newpassword123'
              }
            }.to_json,
            headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['message']).to eq('Password has been reset successfully')
      end

      it 'allows login with new password' do
        put '/api/v1/auth/password',
            params: {
              user: {
                reset_password_token: raw_token,
                password: 'newpassword123',
                password_confirmation: 'newpassword123'
              }
            }.to_json,
            headers: json_headers

        post '/api/v1/auth/login',
             params: {
               user: {
                 email: 'harry@hogwarts.edu',
                 password: 'newpassword123'
               }
             }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:ok)
      end
    end

    context 'with invalid reset token' do
      it 'returns error for invalid token' do
        put '/api/v1/auth/password',
            params: {
              user: {
                reset_password_token: 'invalid_token',
                password: 'newpassword123',
                password_confirmation: 'newpassword123'
              }
            }.to_json,
            headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['error']).to eq('Unable to reset password')
      end
    end

    context 'with password mismatch' do
      it 'returns error' do
        put '/api/v1/auth/password',
            params: {
              user: {
                reset_password_token: raw_token,
                password: 'newpassword123',
                password_confirmation: 'differentpassword'
              }
            }.to_json,
            headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include("Password confirmation doesn't match Password")
      end
    end

    context 'with short password' do
      it 'returns error' do
        put '/api/v1/auth/password',
            params: {
              user: {
                reset_password_token: raw_token,
                password: '123',
                password_confirmation: '123'
              }
            }.to_json,
            headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)

        json = response.parsed_body
        expect(json['errors']).to include('Password is too short (minimum is 6 characters)')
      end
    end
  end
end

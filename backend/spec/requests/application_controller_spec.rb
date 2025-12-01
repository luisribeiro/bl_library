require 'rails_helper'

RSpec.describe ApplicationController do
  describe 'Content-Type validation' do
    let!(:user) { create(:user, :librarian) }

    context 'when POST request has invalid Content-Type' do
      it 'returns unsupported media type error' do
        post '/api/v1/books',
             params: { book: { title: 'Test' } },
             headers: auth_headers(user).merge('Content-Type' => 'text/plain')

        expect(response).to have_http_status(:unsupported_media_type)

        json = response.parsed_body
        expect(json['error']).to eq('Invalid Data')
        expect(json['code']).to eq('invalid_content_type')
      end
    end

    context 'when PUT request has invalid Content-Type' do
      let!(:book) { create(:book) }

      it 'returns unsupported media type error' do
        put "/api/v1/books/#{book.id}",
            params: { book: { title: 'Updated' } },
            headers: auth_headers(user).merge('Content-Type' => 'text/plain')

        expect(response).to have_http_status(:unsupported_media_type)
      end
    end

    context 'when PATCH request has invalid Content-Type' do
      let!(:book) { create(:book) }

      it 'returns unsupported media type error' do
        patch "/api/v1/books/#{book.id}",
              params: { book: { title: 'Updated' } },
              headers: auth_headers(user).merge('Content-Type' => 'text/plain')

        expect(response).to have_http_status(:unsupported_media_type)
      end
    end

    context 'when GET request has no Content-Type' do
      it 'allows the request' do
        get '/api/v1/books', headers: json_headers

        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe 'Accept header validation' do
    context 'when Accept header is not application/json or */*' do
      it 'returns not acceptable error' do
        get '/api/v1/books',
            headers: { 'Accept' => 'text/html' }

        expect(response).to have_http_status(:not_acceptable)

        json = response.parsed_body
        expect(json['error']).to eq('Invalid Data')
        expect(json['code']).to eq('invalid_accept')
      end
    end

    context 'when Accept header is application/json' do
      it 'allows the request' do
        get '/api/v1/books',
            headers: { 'Accept' => 'application/json' }

        expect(response).to have_http_status(:ok)
      end
    end

    context 'when Accept header is */*' do
      it 'allows the request' do
        get '/api/v1/books',
            headers: { 'Accept' => '*/*' }

        expect(response).to have_http_status(:ok)
      end
    end

    context 'when Accept header includes application/json among others' do
      it 'allows the request' do
        get '/api/v1/books',
            headers: { 'Accept' => 'text/html, application/json' }

        expect(response).to have_http_status(:ok)
      end
    end
  end
end

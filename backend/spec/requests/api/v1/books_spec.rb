require 'rails_helper'

RSpec.describe 'Api::V1::Books' do
  describe 'GET /api/v1/books' do
    before do
      create(:book, title: 'Hogwarts: A History', author: 'Bathilda Bagshot')
      create(:book, title: 'Advanced Potion-Making', author: 'Libatius Borage')
      create(:book, title: 'Quidditch Through the Ages', author: 'Kennilworthy Whisp')
    end

    context 'without query parameter' do
      it 'returns all books ordered by title' do
        get '/api/v1/books', headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(3)
        expect(json['meta']).to include('total', 'page', 'per_page', 'total_pages')
        expect(json['data'][0]['title']).to eq('Advanced Potion-Making')
        expect(json['data'][1]['title']).to eq('Hogwarts: A History')
        expect(json['data'][2]['title']).to eq('Quidditch Through the Ages')
      end
    end

    context 'with query parameter' do
      it 'returns filtered books by title' do
        get '/api/v1/books', params: { q: 'Hogwarts' }, headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(1)
        expect(json['data'][0]['title']).to eq('Hogwarts: A History')
      end

      it 'searches by author' do
        get '/api/v1/books', params: { q: 'Borage' }, headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(1)
        expect(json['data'][0]['title']).to eq('Advanced Potion-Making')
      end
    end

    context 'with empty query parameter' do
      it 'returns all books ordered by title' do
        get '/api/v1/books', params: { q: '' }, headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(3)
      end
    end

    context 'with pagination parameters' do
      it 'returns paginated results' do
        get '/api/v1/books', params: { page: 1, per_page: 2 }, headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(2)
        expect(json['meta']['page']).to eq(1)
        expect(json['meta']['per_page']).to eq(2)
        expect(json['meta']['total_pages']).to eq(2)
      end

      it 'limits per_page to maximum of 100' do
        get '/api/v1/books', params: { per_page: 200 }, headers: json_headers

        json = response.parsed_body
        expect(json['meta']['per_page']).to eq(100)
      end
    end
  end

  describe 'GET /api/v1/books/:id' do
    let!(:book) { create(:book, title: 'Hogwarts: A History') }

    context 'when book exists' do
      it 'returns the book' do
        get "/api/v1/books/#{book.id}", headers: json_headers

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['title']).to eq('Hogwarts: A History')
        expect(json['data']).to include('id', 'author', 'genre', 'isbn', 'total_copies', 'available_copies',
                                        'available')
      end
    end

    context 'when book does not exist' do
      it 'returns not found' do
        get '/api/v1/books/999999', headers: json_headers

        expect(response).to have_http_status(:not_found)

        json = response.parsed_body
        expect(json['error']).to eq('Book not found')
        expect(json['code']).to eq('not_found')
      end
    end
  end

  describe 'POST /api/v1/books' do
    let(:valid_params) do
      {
        book: {
          title: 'New Book',
          author: 'Author Name',
          genre: 'Fantasy',
          isbn: '9780545850999',
          total_copies: 5
        }
      }
    end

    context 'without authentication' do
      it 'returns unauthorized' do
        post '/api/v1/books',
             params: valid_params.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:user) { create(:user, :member) }

      it 'returns forbidden' do
        post '/api/v1/books',
             params: valid_params.to_json,
             headers: auth_headers(user)

        expect(response).to have_http_status(:forbidden)

        json = response.parsed_body
        expect(json['code']).to eq('unauthorized')
      end
    end

    context 'with librarian user' do
      let(:user) { create(:user, :librarian) }

      it 'creates a book' do
        expect do
          post '/api/v1/books',
               params: valid_params.to_json,
               headers: auth_headers(user)
        end.to change(Book, :count).by(1)

        expect(response).to have_http_status(:created)

        json = response.parsed_body
        expect(json['data']['title']).to eq('New Book')
        expect(json['data']['author']).to eq('Author Name')
        expect(json['data']['total_copies']).to eq(5)
        expect(json['data']['available_copies']).to eq(5)
      end

      context 'with missing title' do
        it 'returns validation error' do
          invalid_params = valid_params.deep_dup
          invalid_params[:book].delete(:title)

          post '/api/v1/books',
               params: invalid_params.to_json,
               headers: auth_headers(user)

          expect(response).to have_http_status(:unprocessable_content)
        end
      end
    end
  end

  describe 'PUT /api/v1/books/:id' do
    let!(:book) { create(:book, title: 'Original Title', total_copies: 5, available_copies: 5) }

    let(:update_params) do
      {
        book: {
          title: 'Updated Title',
          total_copies: 10
        }
      }
    end

    context 'without authentication' do
      it 'returns unauthorized' do
        put "/api/v1/books/#{book.id}",
            params: update_params.to_json,
            headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:user) { create(:user, :member) }

      it 'returns forbidden' do
        put "/api/v1/books/#{book.id}",
            params: update_params.to_json,
            headers: auth_headers(user)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with librarian user' do
      let(:user) { create(:user, :librarian) }

      it 'updates the book' do
        put "/api/v1/books/#{book.id}",
            params: update_params.to_json,
            headers: auth_headers(user)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['title']).to eq('Updated Title')
        expect(json['data']['total_copies']).to eq(10)
        expect(json['data']['available_copies']).to eq(10)
      end

      context 'when book does not exist' do
        it 'returns not found' do
          put '/api/v1/books/999999',
              params: update_params.to_json,
              headers: auth_headers(user)

          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end

  describe 'DELETE /api/v1/books/:id' do
    let!(:book) { create(:book) }

    context 'without authentication' do
      it 'returns unauthorized' do
        delete "/api/v1/books/#{book.id}",
               headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:user) { create(:user, :member) }

      it 'returns forbidden' do
        delete "/api/v1/books/#{book.id}",
               headers: auth_headers(user)

        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'with librarian user' do
      let(:user) { create(:user, :librarian) }

      it 'deletes the book' do
        expect do
          delete "/api/v1/books/#{book.id}",
                 headers: auth_headers(user)
        end.to change(Book, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end

      context 'when book does not exist' do
        it 'returns not found' do
          delete '/api/v1/books/999999',
                 headers: auth_headers(user)

          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end
end

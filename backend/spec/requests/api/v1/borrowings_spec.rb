require 'rails_helper'

RSpec.describe 'Api::V1::Borrowings' do
  describe 'GET /api/v1/borrowings' do
    context 'without authentication' do
      it 'returns unauthorized' do
        get '/api/v1/borrowings', headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:user) { create(:user, :member) }
      let(:other_user) { create(:user, :member) }

      before do
        create(:borrowing, user: user)
        create(:borrowing, :returned, user: user)
        create(:borrowing, user: other_user)
      end

      it 'returns only user borrowings' do
        get '/api/v1/borrowings', headers: auth_headers(user)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(2)
        expect(json['meta']).to include('total', 'page', 'per_page', 'total_pages')
      end

      context 'with status filter' do
        it 'filters by active status' do
          get '/api/v1/borrowings', params: { status: 'active' }, headers: auth_headers(user)

          expect(response).to have_http_status(:ok)

          json = response.parsed_body
          expect(json['data'].length).to eq(1)
          expect(json['data'][0]['active']).to be(true)
        end

        it 'filters by returned status' do
          get '/api/v1/borrowings', params: { status: 'returned' }, headers: auth_headers(user)

          expect(response).to have_http_status(:ok)

          json = response.parsed_body
          expect(json['data'].length).to eq(1)
          expect(json['data'][0]['active']).to be(false)
        end
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }
      let(:member1) { create(:user, :member) }
      let(:member2) { create(:user, :member) }

      before do
        create(:borrowing, user: member1)
        create(:borrowing, user: member2)
        create(:borrowing, :returned, user: member1)
      end

      it 'returns all borrowings' do
        get '/api/v1/borrowings', headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data'].length).to eq(3)
      end
    end
  end

  describe 'POST /api/v1/borrowings' do
    let!(:book) { create(:book, available_copies: 2) }

    context 'without authentication' do
      it 'returns unauthorized' do
        post '/api/v1/borrowings',
             params: { borrowing: { book_id: book.id } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with authenticated user' do
      let(:user) { create(:user, :member) }

      it 'creates a borrowing' do
        expect do
          post '/api/v1/borrowings',
               params: { borrowing: { book_id: book.id } }.to_json,
               headers: auth_headers(user)
        end.to change(Borrowing, :count).by(1)

        expect(response).to have_http_status(:created)

        json = response.parsed_body
        expect(json['data']['book_id']).to eq(book.id)
        expect(json['data']['active']).to be(true)
        expect(json['data']).to include('borrowed_at', 'due_date')
      end

      it 'decrements available copies' do
        expect do
          post '/api/v1/borrowings',
               params: { borrowing: { book_id: book.id } }.to_json,
               headers: auth_headers(user)
        end.to change { book.reload.available_copies }.from(2).to(1)
      end

      context 'when book is not available' do
        let!(:unavailable_book) { create(:book, :unavailable) }

        it 'returns unprocessable entity' do
          post '/api/v1/borrowings',
               params: { borrowing: { book_id: unavailable_book.id } }.to_json,
               headers: auth_headers(user)

          expect(response).to have_http_status(:unprocessable_content)

          json = response.parsed_body
          expect(json['code']).to eq('book_not_available')
        end
      end

      context 'when user already borrowed the book' do
        before { create(:borrowing, user: user, book: book) }

        it 'returns unprocessable entity' do
          post '/api/v1/borrowings',
               params: { borrowing: { book_id: book.id } }.to_json,
               headers: auth_headers(user)

          expect(response).to have_http_status(:unprocessable_content)

          json = response.parsed_body
          expect(json['code']).to eq('already_borrowed')
        end
      end

      context 'when book does not exist' do
        it 'returns not found' do
          post '/api/v1/borrowings',
               params: { borrowing: { book_id: 999_999 } }.to_json,
               headers: auth_headers(user)

          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end

  describe 'PATCH /api/v1/borrowings/:id/return' do
    let(:member) { create(:user, :member) }
    let(:book) { create(:book, available_copies: 0, total_copies: 1) }
    let!(:borrowing) { create(:borrowing, user: member, book: book) }

    context 'without authentication' do
      it 'returns unauthorized' do
        patch "/api/v1/borrowings/#{borrowing.id}/return", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      it 'returns forbidden' do
        patch "/api/v1/borrowings/#{borrowing.id}/return",
              headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)

        json = response.parsed_body
        expect(json['code']).to eq('unauthorized')
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }

      it 'returns the book' do
        patch "/api/v1/borrowings/#{borrowing.id}/return",
              headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['active']).to be(false)
        expect(json['data']['returned_at']).to be_present
      end

      it 'increments available copies' do
        expect do
          patch "/api/v1/borrowings/#{borrowing.id}/return",
                headers: auth_headers(librarian)
        end.to change { book.reload.available_copies }.from(0).to(1)
      end

      context 'when borrowing does not exist' do
        it 'returns not found' do
          patch '/api/v1/borrowings/999999/return',
                headers: auth_headers(librarian)

          expect(response).to have_http_status(:not_found)
        end
      end

      context 'when book is already returned' do
        let!(:returned_borrowing) { create(:borrowing, :returned, user: member) }

        it 'returns unprocessable entity' do
          patch "/api/v1/borrowings/#{returned_borrowing.id}/return",
                headers: auth_headers(librarian)

          expect(response).to have_http_status(:unprocessable_content)

          json = response.parsed_body
          expect(json['code']).to eq('validation_error')
        end
      end
    end
  end
end

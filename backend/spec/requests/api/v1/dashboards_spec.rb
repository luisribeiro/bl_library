require 'rails_helper'

RSpec.describe 'Api::V1::Dashboards' do
  describe 'GET /api/v1/dashboard' do
    context 'without authentication' do
      it 'returns unauthorized' do
        get '/api/v1/dashboard', headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with member user' do
      let(:member) { create(:user, :member) }

      it 'returns forbidden' do
        get '/api/v1/dashboard', headers: auth_headers(member)

        expect(response).to have_http_status(:forbidden)

        json = response.parsed_body
        expect(json['code']).to eq('unauthorized')
      end
    end

    context 'with librarian user' do
      let(:librarian) { create(:user, :librarian) }

      before do
        create_list(:book, 3)
        create(:borrowing)
        create(:borrowing, :overdue)
        create(:borrowing, :due_today)
        create(:borrowing, :returned)
      end

      it 'returns dashboard data' do
        get '/api/v1/dashboard', headers: auth_headers(librarian)

        expect(response).to have_http_status(:ok)

        json = response.parsed_body
        expect(json['data']['type']).to eq('librarian_dashboard')
        expect(json['data']['attributes']).to include(
          'total_books',
          'total_borrowed',
          'due_today_count',
          'overdue_count'
        )
      end

      it 'returns correct counts' do
        get '/api/v1/dashboard', headers: auth_headers(librarian)

        json = response.parsed_body
        attributes = json['data']['attributes']

        expect(attributes['total_books']).to eq(7)
        expect(attributes['total_borrowed']).to eq(3)
        expect(attributes['overdue_count']).to be >= 1
      end
    end
  end
end

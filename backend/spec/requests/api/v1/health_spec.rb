require 'rails_helper'

RSpec.describe 'Api::V1::Health' do
  describe 'GET /api/v1/health' do
    context 'when all services are healthy' do
      it 'returns ok status' do
        get '/api/v1/health', headers: json_headers

        expect(response).to have_http_status(:ok)
      end

      it 'returns health check details' do
        get '/api/v1/health', headers: json_headers

        json = response.parsed_body
        expect(json['status']).to eq('ok')
        expect(json['environment']).to eq('test')
        expect(json['version']).to eq('1.0.0')
        expect(json).to have_key('timestamp')
      end

      it 'returns database check' do
        get '/api/v1/health', headers: json_headers

        json = response.parsed_body
        expect(json['checks']['database']['status']).to eq('ok')
        expect(json['checks']['database']).to have_key('response_time_ms')
      end

      it 'returns redis check' do
        get '/api/v1/health', headers: json_headers

        json = response.parsed_body
        expect(json['checks']['redis']['status']).to eq('ok')
        expect(json['checks']['redis']).to have_key('response_time_ms')
      end
    end

    context 'when database is unavailable' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute).and_raise(StandardError.new('Connection failed'))
      end

      it 'returns degraded status' do
        get '/api/v1/health', headers: json_headers

        expect(response).to have_http_status(:service_unavailable)

        json = response.parsed_body
        expect(json['status']).to eq('degraded')
        expect(json['checks']['database']['status']).to eq('error')
        expect(json['checks']['database']['message']).to eq('Connection failed')
      end
    end

    context 'when redis is unavailable' do
      before do
        allow(REDIS_POOL).to receive(:with).and_raise(StandardError.new('Redis connection failed'))
      end

      it 'returns degraded status' do
        get '/api/v1/health', headers: json_headers

        expect(response).to have_http_status(:service_unavailable)

        json = response.parsed_body
        expect(json['status']).to eq('degraded')
        expect(json['checks']['redis']['status']).to eq('error')
        expect(json['checks']['redis']['message']).to eq('Redis connection failed')
      end
    end
  end
end

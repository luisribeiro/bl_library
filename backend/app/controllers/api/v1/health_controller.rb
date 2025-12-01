module Api
  module V1
    class HealthController < ApplicationController
      def show
        checks = {
          database: database_check,
          redis: redis_check
        }

        healthy = checks.values.all? { |check| check[:status] == 'ok' }

        render json: {
          status: healthy ? 'ok' : 'degraded',
          timestamp: Time.current.iso8601,
          version: ENV.fetch('APP_VERSION', '1.0.0'),
          environment: Rails.env,
          checks: checks
        }, status: healthy ? :ok : :service_unavailable
      end

      private

      def database_check
        start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        ActiveRecord::Base.connection.execute('SELECT 1')
        response_time = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round(2)

        { status: 'ok', response_time_ms: response_time }
      rescue StandardError => e
        { status: 'error', message: e.message }
      end

      def redis_check
        start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        REDIS_POOL.with(&:ping)
        response_time = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round(2)

        { status: 'ok', response_time_ms: response_time }
      rescue StandardError => e
        { status: 'error', message: e.message }
      end
    end
  end
end

RSpec.configure do |config|
  config.before(:each, type: :request) do
    redis_mock = instance_double(Redis, ping: 'PONG', keys: [], del: 0)
    allow(REDIS_POOL).to receive(:with).and_yield(redis_mock)
  end
end

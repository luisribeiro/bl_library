REDIS_POOL = ConnectionPool.new(size: ENV.fetch('REDIS_POOL_SIZE', 5).to_i) do
  Redis.new(url: ENV.fetch('REDIS_CACHE_URL', ENV.fetch('REDIS_URL', 'redis://redis:6379/0')))
end

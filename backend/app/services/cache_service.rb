class CacheService
  BOOKS_LIST_TTL = 30.minutes
  BOOKS_DETAIL_TTL = 30.minutes
  DASHBOARD_TTL = 5.minutes
  JWT_TTL = 5.minutes

  class << self
    def fetch(key, expires_in: BOOKS_LIST_TTL, &)
      Rails.cache.fetch(key, expires_in: expires_in, &)
    end

    def delete(key)
      Rails.cache.delete(key)
    end

    def delete_matched(pattern)
      REDIS_POOL.with do |redis|
        keys = redis.keys(pattern)
        redis.del(*keys) if keys.any?
      end
    end

    def clear_books_cache
      delete_matched('books:*')
    end

    def clear_book_detail_cache(book_id)
      delete("books:detail:#{book_id}")
    end

    def clear_dashboard_cache
      delete('dashboard:librarian')
    end

    def books_list_key(page:, per_page:)
      "books:list:page_#{page}:per_#{per_page}"
    end

    def books_search_key(query:, page:, per_page:)
      "books:search:#{query}:page_#{page}:per_#{per_page}"
    end

    def book_detail_key(id)
      "books:detail:#{id}"
    end

    def dashboard_key
      'dashboard:librarian'
    end

    def user_jti_key(user_id)
      "user:jti:#{user_id}"
    end
  end
end

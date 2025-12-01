FactoryBot.define do
  factory :book do
    title { 'Hogwarts: A History' }
    author { 'Bathilda Bagshot' }
    genre { 'History' }
    sequence(:isbn) { |n| "978054585#{n.to_s.rjust(4, '0')}" }
    total_copies { 5 }
    available_copies { 5 }

    trait :unavailable do
      available_copies { 0 }
    end

    trait :single_copy do
      total_copies { 1 }
      available_copies { 1 }
    end
  end
end

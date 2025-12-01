FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@hogwarts.edu" }
    password { 'hogwarts123' }
    name { 'Test User' }
    role { :member }

    trait :librarian do
      role { :librarian }
      name { 'Madam Pince' }
    end

    trait :member do
      role { :member }
      name { 'Harry Potter' }
    end
  end
end

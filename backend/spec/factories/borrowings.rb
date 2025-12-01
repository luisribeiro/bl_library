FactoryBot.define do
  factory :borrowing do
    user
    book
    borrowed_at { Time.current }
    due_date { 14.days.from_now }
    returned_at { nil }

    trait :returned do
      returned_at { Time.current }
    end

    trait :overdue do
      borrowed_at { 20.days.ago }
      due_date { 6.days.ago }
    end

    trait :due_today do
      borrowed_at { 14.days.ago }
      due_date { Time.current }
    end
  end
end

# frozen_string_literal: true

FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    status { 'todo' }
    due_date { Time.zone.today + 7.days }
    association :user
  end
end

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "candidate#{n}@example.com" }
    password { "password123" }
    role { :candidate }
  end
end

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "candidate#{n}@example.com" }
    password { "password123" }
    role { :candidate }

    trait :admin do
      sequence(:email) { |n| "admin#{n}@example.com" }
      role { :admin }
      skip_candidate_profile_creation { true }
    end

    trait :recruiter do
      sequence(:email) { |n| "recruiter#{n}@example.com" }
      role { :recruiter }
      skip_candidate_profile_creation { true }
    end
  end
end

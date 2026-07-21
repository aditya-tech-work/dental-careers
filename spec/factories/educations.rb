FactoryBot.define do
  factory :education do
    candidate_profile { nil }
    institution { "MyString" }
    course { "MyString" }
    city_country { "MyString" }
    level { 1 }
    start_date { "2026-07-21" }
    end_date { "2026-07-21" }
    source { 1 }
  end
end

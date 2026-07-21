FactoryBot.define do
  factory :education do
    candidate_profile
    institution { "MyString" }
    course { "MyString" }
    city_country { "MyString" }
    level { :bachelor }
    start_date { "2026-07-21" }
    end_date { "2026-07-21" }
    source { :manual }
  end
end

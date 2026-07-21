FactoryBot.define do
  factory :candidate_language do
    candidate_profile { nil }
    language { nil }
    level { "MyString" }
    source { 1 }
  end
end

FactoryBot.define do
  factory :candidate_language do
    candidate_profile
    language
    level { "B2" }
    source { :manual }
  end
end

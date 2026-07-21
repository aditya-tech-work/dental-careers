FactoryBot.define do
  factory :candidate_skill do
    candidate_profile { nil }
    skill { nil }
    source { 1 }
    freetext_suggestion { "MyString" }
  end
end

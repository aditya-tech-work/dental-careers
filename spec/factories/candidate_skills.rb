FactoryBot.define do
  factory :candidate_skill do
    candidate_profile
    skill
    source { :manual }
    freetext_suggestion { "MyString" }
  end
end

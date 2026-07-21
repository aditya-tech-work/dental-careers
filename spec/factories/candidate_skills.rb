FactoryBot.define do
  factory :candidate_skill do
    candidate_profile
    skill
    source { :manual }
    freetext_suggestion { nil }

    trait :freetext do
      skill { nil }
      freetext_suggestion { "Unknown CV skill" }
    end
  end
end

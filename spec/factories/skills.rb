FactoryBot.define do
  factory :skill do
    sequence(:name) { |n| "Skill #{n}" }
    function_group { "general_dentist" }
  end
end

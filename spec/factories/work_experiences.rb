FactoryBot.define do
  factory :work_experience do
    candidate_profile { nil }
    job_title { "MyString" }
    company_name { "MyString" }
    responsibilities { "MyText" }
    start_date { "2026-07-21" }
    end_date { "2026-07-21" }
    current_job { false }
    source { 1 }
  end
end

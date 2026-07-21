FactoryBot.define do
  factory :candidate_profile do
    user { nil }
    first_name { "MyString" }
    last_name { "MyString" }
    email { "MyString" }
    phone { "MyString" }
    city { "MyString" }
    country { "MyString" }
    desired_job_function { "MyString" }
    preferred_regions { "MyString" }
    max_travel_time { 1 }
    transport_types { "MyString" }
    search_status { 1 }
    reason_for_looking { "MyText" }
    employment_types { "MyString" }
    desired_gross_salary { "9.99" }
    desired_percentage { "9.99" }
    average_daily_revenue { "9.99" }
    big_status { 1 }
    big_number { "MyString" }
    years_experience { "9.99" }
    available_from { "2026-07-21" }
    notice_period { "MyString" }
    motivation { "MyText" }
    internal_notes { "MyText" }
    professional_summary { "MyText" }
    consent_given_at { "2026-07-21 14:09:17" }
    onboarding_step { 1 }
  end
end

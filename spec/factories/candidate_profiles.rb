FactoryBot.define do
  factory :candidate_profile do
    user { create(:user, skip_candidate_profile_creation: true) }
    first_name { "Ava" }
    last_name { "Jansen" }
    sequence(:email) { |n| "ava#{n}@example.com" }
    phone { "+31 20 123 4567" }
    city { "Amsterdam" }
    country { "Netherlands" }
    desired_job_function { "general_dentist" }
    preferred_regions { [ "Amsterdam" ] }
    max_travel_time { 1 }
    transport_types { [ "car" ] }
    search_status { :active }
    reason_for_looking { "MyText" }
    employment_types { [ "employed" ] }
    desired_gross_salary { "9.99" }
    desired_percentage { "9.99" }
    average_daily_revenue { "9.99" }
    big_status { :big_registered }
    big_number { "MyString" }
    years_experience { "9.99" }
    available_from { "2026-07-21" }
    notice_period { "MyString" }
    motivation { "MyText" }
    internal_notes { "MyText" }
    professional_summary { "MyText" }
    consent_given_at { "2026-07-21 14:09:17" }
    available_days { [ "monday" ] }
    onboarding_step { :profile_review }
  end
end

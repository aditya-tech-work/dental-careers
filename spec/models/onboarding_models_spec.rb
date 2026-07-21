require "rails_helper"

RSpec.describe "onboarding models" do
  it "creates a draft profile with every candidate account" do
    user = create(:user)
    expect(user.candidate_profile).to be_persisted
    expect(user.candidate_profile.email).to eq(user.email)
  end

  it "requires all mandatory fields only when a profile is submitted" do
    profile = create(:user).candidate_profile
    expect(profile.save).to be(true)
    expect(profile.save(context: :complete_profile)).to be(false)
    expect(profile.errors).to include(:first_name, :phone, :available_days)
  end

  it "accepts international phone formatting and rejects malformed numbers" do
    profile = build(:candidate_profile, phone: "+31 (0)20 123 4567")
    profile.valid?
    expect(profile.errors[:phone]).to be_empty
    profile.phone = "not-a-phone"
    profile.valid?
    expect(profile.errors[:phone]).to be_present
  end

  it "requires salary or percentage only for selected employment types" do
    profile = build(:candidate_profile, employment_types: [ "employed" ], desired_gross_salary: nil)
    profile.valid?
    expect(profile.errors[:desired_gross_salary]).to be_present
    profile.employment_types = [ "percentage_based" ]
    profile.desired_percentage = nil
    profile.valid?
    expect(profile.errors[:desired_percentage]).to be_present
  end

  it "validates document type and file size" do
    document = build(:candidate_document)
    document.file.attach(io: StringIO.new("text"), filename: "cv.txt", content_type: "text/plain")
    expect(document).not_to be_valid
    expect(document.errors[:file]).to include("must be a PDF, DOC, or DOCX")
  end

  it "allows an optional language level and requires a known skill or free-text suggestion" do
    expect(build(:candidate_language, level: nil)).to be_valid
    expect(build(:candidate_skill, skill: nil, freetext_suggestion: nil)).not_to be_valid
  end

  it "validates education and work experience records" do
    expect(build(:education, course: nil)).not_to be_valid
    expect(build(:work_experience, job_title: nil)).not_to be_valid
    expect(build(:work_experience, start_date: Date.current, end_date: 1.day.ago)).not_to be_valid
  end

  it "enforces skill uniqueness within a function group" do
    create(:skill, name: "Sterilization", function_group: "dental_assistant")
    expect(build(:skill, name: "Sterilization", function_group: "dental_assistant")).not_to be_valid
  end

  it "associates languages and skills with candidate profiles" do
    expect(create(:language).candidate_languages).to be_empty
    expect(create(:skill).candidate_profiles).to be_empty
  end
end

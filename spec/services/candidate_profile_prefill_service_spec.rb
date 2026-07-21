require "rails_helper"

RSpec.describe CandidateProfilePrefillService do
  let(:profile) { create(:user).candidate_profile }

  it "prefills blank personal fields and leaves already-filled values alone" do
    profile.update_columns(first_name: "Existing", email: profile.email)

    described_class.new(profile, {
      first_name: "Ava",
      last_name: "Jansen",
      email: "other@example.com",
      phone: "+31 20 123 4567",
      city: "Amsterdam",
      country: "Netherlands",
      desired_job_function: "general_dentist",
      years_experience: 5,
      professional_summary: "Experienced dentist"
    }).call

    profile.reload
    expect(profile.first_name).to eq("Existing")
    expect(profile.last_name).to eq("Jansen")
    expect(profile.email).to eq(profile.user.email)
    expect(profile.city).to eq("Amsterdam")
    expect(profile.desired_job_function).to eq("general_dentist")
    expect(profile.years_experience).to eq(5)
  end

  it "does not invent job functions outside the platform categories" do
    described_class.new(profile, { desired_job_function: "astronaut" }).call
    expect(profile.reload.desired_job_function).to be_nil
  end

  it "creates languages, education, and work experience records from CV data" do
    described_class.new(profile, {
      languages: [ { name: "Dutch", level: "native" } ],
      educations: [ { course: "Dentistry", institution: "ACTA", level: "master", start_date: "2015-09-01" } ],
      work_experiences: [
        { job_title: "Dentist", company_name: "Smile Clinic", current_job: true },
        { job_title: "Assistant", company_name: "City Dental", start_date: "2018-01-01", end_date: "2019-01-01" }
      ]
    }).call

    profile.reload
    expect(profile.languages.map(&:name)).to include("Dutch")
    expect(profile.educations.map(&:course)).to eq([ "Dentistry" ])
    expect(profile.work_experiences.map(&:company_name)).to contain_exactly("Smile Clinic", "City Dental")
  end

  it "matches known skills and stores unknown skills as free-text suggestions" do
    known = create(:skill, name: "Sterilization", function_group: "dental_assistant")

    described_class.new(profile, { skills: [ "Sterilization", "Invented Skill" ] }).call

    profile.reload
    expect(profile.skills).to include(known)
    expect(profile.candidate_skills.where(skill_id: nil).pluck(:freetext_suggestion)).to eq([ "Invented Skill" ])
  end
end

require "rails_helper"

RSpec.describe CandidateProfile, type: :model do
  subject(:profile) { build(:candidate_profile) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:candidate_documents).dependent(:destroy) }
    it { is_expected.to have_many(:educations).dependent(:destroy) }
    it { is_expected.to have_many(:work_experiences).dependent(:destroy) }
    it { is_expected.to have_many(:candidate_skills).dependent(:destroy) }
    it { is_expected.to have_many(:skills).through(:candidate_skills) }
    it { is_expected.to have_many(:candidate_languages).dependent(:destroy) }
    it { is_expected.to have_many(:languages).through(:candidate_languages) }
  end

  describe "complete_profile validations" do
    it "accepts a fully completed profile" do
      language = create(:language)
      profile.candidate_languages.build(language: language, level: "B2")
      expect(profile.save(context: :complete_profile)).to be(true)
    end

    it "requires preferred regions, available days, and at least one language" do
      profile.preferred_regions = []
      profile.available_days = []
      profile.candidate_languages = []
      profile.valid?(:complete_profile)

      expect(profile.errors).to include(:preferred_regions, :available_days, :candidate_languages)
    end

    it "requires a BIG number when BIG status is registered" do
      profile.big_status = :big_registered
      profile.big_number = nil
      profile.valid?(:complete_profile)
      expect(profile.errors[:big_number]).to be_present
    end

    it "rejects job functions outside the platform categories" do
      profile.desired_job_function = "astronaut"
      profile.valid?(:complete_profile)
      expect(profile.errors[:desired_job_function]).to be_present
    end
  end

  describe "relevance helpers" do
    it "marks BIG and salary fields according to function and employment type" do
      profile.desired_job_function = "general_dentist"
      profile.employment_types = [ "employed" ]
      expect(profile).to be_big_relevant
      expect(profile).to be_salary_relevant
      expect(profile).not_to be_percentage_relevant

      profile.desired_job_function = "dental_assistant"
      profile.employment_types = [ "freelance" ]
      expect(profile).not_to be_big_relevant
      expect(profile).to be_percentage_relevant
    end
  end

  describe "skill assignment" do
    it "assigns skills through skill_ids without looking up CandidateSkill primary keys" do
      profile.save!
      first_skill = create(:skill, name: "Endodontics")
      second_skill = create(:skill, name: "Surgery")

      profile.skill_ids = [ first_skill.id, second_skill.id ]
      expect(profile.skills).to contain_exactly(first_skill, second_skill)
    end
  end
end

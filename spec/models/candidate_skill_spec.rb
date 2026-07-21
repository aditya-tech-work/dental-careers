require "rails_helper"

RSpec.describe CandidateSkill, type: :model do
  it "accepts a known platform skill" do
    expect(build(:candidate_skill, skill: create(:skill))).to be_valid
  end

  it "accepts free-text suggestions without a known skill, per the PRD" do
    expect(build(:candidate_skill, :freetext)).to be_valid
  end

  it "rejects rows with neither a skill nor free-text suggestion" do
    skill = build(:candidate_skill, skill: nil, freetext_suggestion: nil)
    expect(skill).not_to be_valid
    expect(skill.errors[:base]).to include("must have a skill or a freetext suggestion")
  end
end

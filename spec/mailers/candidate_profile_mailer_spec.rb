require "rails_helper"

RSpec.describe CandidateProfileMailer, type: :mailer do
  describe "submitted_notification" do
    let(:recruiter) { create(:user, role: :recruiter) }
    let(:profile) { create(:candidate_profile) }
    let(:mail) { recruiter && CandidateProfileMailer.submitted_notification(profile) }

    it "renders the headers" do
      expect(mail.subject).to eq("New candidate profile submitted: Ava Jansen")
      expect(mail.to).to eq([ recruiter.email ])
    end

    it "renders the body" do
      expect(mail.body.encoded).to include("A new candidate profile was submitted")
    end
  end
end

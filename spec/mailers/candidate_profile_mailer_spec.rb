require "rails_helper"

RSpec.describe CandidateProfileMailer, type: :mailer do
  describe "submitted_notification" do
    let!(:admin) { create(:user, :admin, email: "admin@example.com") }
    let!(:recruiter) { create(:user, :recruiter, email: "recruiter@example.com") }
    let(:profile) { create(:candidate_profile) }
    let(:mail) { described_class.submitted_notification(profile) }

    it "notifies every admin and recruiter" do
      expect(mail.subject).to eq("New candidate profile submitted: Ava Jansen")
      expect(mail.to).to contain_exactly(admin.email, recruiter.email)
    end

    it "includes a link to the admin profile page" do
      expect(mail.body.encoded).to include("A new candidate profile was submitted")
      expect(mail.body.encoded).to include(admin_candidate_profile_url(profile))
    end

    it "does not send when no staff accounts exist" do
      User.staff.delete_all
      expect(described_class.submitted_notification(profile).message).to be_a(ActionMailer::Base::NullMail)
    end
  end
end

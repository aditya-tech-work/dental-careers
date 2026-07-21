require "rails_helper"

RSpec.describe "Candidate onboarding", type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  it "allows a candidate to continue manually" do
    patch skip_parsing_onboarding_path
    expect(response).to redirect_to(onboarding_path)
    expect(user.candidate_profile.reload).to be_profile_review
  end

  it "allows a candidate to switch between the CV and profile steps" do
    patch review_profile_onboarding_path
    expect(user.candidate_profile.reload).to be_profile_review

    patch show_cv_upload_onboarding_path
    expect(user.candidate_profile.reload).to be_cv_upload
  end

  it "renders validation errors rather than completing an invalid profile" do
    patch complete_profile_onboarding_path, params: { candidate_profile: { first_name: "" } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(user.candidate_profile.reload).to be_profile_review
  end

  it "requires authentication" do
    sign_out user
    get onboarding_path
    expect(response).to redirect_to(new_user_session_path)
  end
end

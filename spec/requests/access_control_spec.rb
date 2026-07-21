require "rails_helper"

RSpec.describe "Access control", type: :request do
  it "redirects candidates away from recruiter pages" do
    sign_in create(:user)
    get admin_candidate_profiles_path
    expect(response).to redirect_to(root_path)
  end

  it "allows an admin to view candidate profiles" do
    admin = create(:user, role: :admin)
    sign_in admin
    get admin_candidate_profiles_path
    expect(response).to have_http_status(:ok)
  end

  it "does not allow another candidate to download a CV" do
    owner = create(:user)
    document = create(:candidate_document, candidate_profile: owner.candidate_profile)
    sign_in create(:user)
    get download_candidate_document_path(document)
    expect(response).to redirect_to(root_path)
  end
end

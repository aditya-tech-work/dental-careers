require "rails_helper"

RSpec.describe "Access control", type: :request do
  def attach_cv!(document)
    document.file.attach(
      io: StringIO.new("%PDF-1.4 sample"),
      filename: "cv.pdf",
      content_type: "application/pdf"
    )
    document.update!(
      original_filename: "cv.pdf",
      content_type: "application/pdf",
      file_size: document.file.byte_size
    )
  end

  it "redirects candidates away from recruiter pages" do
    sign_in create(:user)
    get admin_candidate_profiles_path
    expect(response).to redirect_to(root_path)
  end

  it "allows an admin to view candidate profiles" do
    sign_in create(:user, :admin)
    get admin_candidate_profiles_path
    expect(response).to have_http_status(:ok)
  end

  it "allows a recruiter to view a completed candidate profile" do
    profile = create(:candidate_profile, onboarding_step: :completed)
    sign_in create(:user, :recruiter)

    get admin_candidate_profile_path(profile)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(profile.first_name)
  end

  it "requires authentication to download a CV" do
    owner = create(:user)
    document = create(:candidate_document, candidate_profile: owner.candidate_profile)
    attach_cv!(document)

    get download_candidate_document_path(document)
    expect(response).to redirect_to(new_user_session_path)
  end

  it "allows the owning candidate to download their CV through the private endpoint" do
    owner = create(:user)
    document = create(:candidate_document, candidate_profile: owner.candidate_profile)
    attach_cv!(document)
    sign_in owner

    get download_candidate_document_path(document)
    expect(response).to have_http_status(:ok)
    expect(response.headers["Content-Disposition"]).to include("attachment")
    expect(response.headers["Content-Disposition"]).to include("cv.pdf")
    expect(response.body).to include("%PDF")
  end

  it "allows admins and recruiters to download a candidate CV" do
    owner = create(:user)
    document = create(:candidate_document, candidate_profile: owner.candidate_profile)
    attach_cv!(document)

    [ create(:user, :admin), create(:user, :recruiter) ].each do |staff|
      sign_in staff
      get download_candidate_document_path(document)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("%PDF")
      sign_out staff
    end
  end

  it "does not allow another candidate to download a CV" do
    owner = create(:user)
    document = create(:candidate_document, candidate_profile: owner.candidate_profile)
    attach_cv!(document)
    sign_in create(:user)

    get download_candidate_document_path(document)
    expect(response).to redirect_to(root_path)
  end
end

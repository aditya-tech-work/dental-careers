require "rails_helper"

RSpec.describe "Registration", type: :request do
  it "creates a candidate account and redirects to onboarding" do
    expect {
      post user_registration_path, params: {
        user: {
          email: "new-candidate@example.com",
          password: "password123",
          password_confirmation: "password123",
          role: "admin"
        }
      }
    }.to change(User, :count).by(1)

    user = User.find_by!(email: "new-candidate@example.com")
    expect(response).to redirect_to(onboarding_path)
    expect(user).to be_candidate
    expect(user.candidate_profile).to be_persisted
  end

  it "renders the signup form" do
    get new_user_registration_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Create my account")
  end
end

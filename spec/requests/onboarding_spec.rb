require "rails_helper"

RSpec.describe "Candidate onboarding", type: :request do
  let(:user) { create(:user) }
  let(:profile) { user.candidate_profile }
  let!(:language) { create(:language, name: "Dutch") }
  let!(:skill) { create(:skill, name: "Endodontics", function_group: "general_dentist") }

  before { sign_in user }

  def complete_profile_params(overrides = {})
    {
      consent: "1",
      candidate_profile: {
        first_name: "Ava",
        last_name: "Jansen",
        email: user.email,
        phone: "+31 20 123 4567",
        city: "Amsterdam",
        country: "Netherlands",
        desired_job_function: "general_dentist",
        preferred_regions: [ "Amsterdam, Utrecht" ],
        max_travel_time: 45,
        transport_types: [ "bike", "public_transport" ],
        search_status: "active",
        employment_types: [ "employed" ],
        desired_gross_salary: 6500,
        years_experience: 4,
        big_status: "big_registered",
        big_number: "12345678901",
        available_from: Date.current,
        available_days: [ "monday", "tuesday" ],
        notice_period: "1 month",
        motivation: "Looking for a great practice",
        professional_summary: "Dentist with clinic experience",
        skill_ids: [ "", skill.id ],
        candidate_languages_attributes: {
          "0" => { language_id: language.id, level: "native" }
        },
        educations_attributes: {
          "0" => { course: "Dentistry", institution: "ACTA", level: "master" }
        },
        work_experiences_attributes: {
          "0" => { job_title: "Dentist", company_name: "Smile Clinic", current_job: true }
        }
      }.merge(overrides)
    }
  end

  it "allows a candidate to continue manually" do
    patch skip_parsing_onboarding_path
    expect(response).to redirect_to(onboarding_path)
    expect(response).to have_http_status(:see_other)
    expect(profile.reload).to be_profile_review

    follow_redirect!
    expect(response.media_type).to eq(Mime[:html])
    expect(response.body).to include("Make your profile stand out")
  end

  it "returns parsing status as a turbo stream without hijacking the HTML show page" do
    create(:candidate_document, candidate_profile: profile, parsing_status: :completed)

    get parsing_status_onboarding_path, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    expect(response.media_type).to eq(Mime[:turbo_stream])
    expect(response.body).to include("<turbo-stream")
    expect(response.body).to include("upload_panel")
    expect(response.body).to include("Review my profile")

    get onboarding_path, headers: { "Accept" => "text/vnd.turbo-stream.html, text/html" }
    expect(response.media_type).to eq(Mime[:html])
    expect(response.body).to include("Drop your CV here")
    expect(response.body).not_to include("<turbo-stream")
  end
  it "allows a candidate to switch between the CV and profile steps" do
    patch review_profile_onboarding_path
    expect(profile.reload).to be_profile_review

    patch show_cv_upload_onboarding_path
    expect(profile.reload).to be_cv_upload
  end

  it "shows the CV upload step by default and the profile form after review" do
    get onboarding_path
    expect(response.body).to include("Drop your CV here")

    patch review_profile_onboarding_path
    get onboarding_path
    expect(response.body).to include("Make your profile stand out")
    expect(response.body).to include("*")
    expect(response.body).to include("Transport type")
    expect(response.body).to include("name=\"candidate_profile[skill_ids][]\"")
    expect(response.body).not_to include("candidate_skill_ids")
  end

  it "uploads a CV, stores the document, and enqueues parsing" do
    tempfile = Tempfile.new([ "cv", ".pdf" ])
    tempfile.write("%PDF-1.4 sample")
    tempfile.rewind
    pdf = Rack::Test::UploadedFile.new(tempfile.path, "application/pdf", original_filename: "cv.pdf")

    expect {
      patch upload_cv_onboarding_path,
            params: { cv_file: pdf },
            headers: { "Accept" => "text/vnd.turbo-stream.html" }
    }.to have_enqueued_job(ParseCandidateCvJob)

    expect(response).to have_http_status(:ok)
    document = profile.candidate_documents.order(:created_at).last
    expect(document).to be_pending
    expect(document.file).to be_attached
    expect(profile.reload).to be_cv_upload
  ensure
    tempfile.close!
  end

  it "rejects invalid CV file types during upload" do
    tempfile = Tempfile.new([ "cv", ".txt" ])
    tempfile.write("not a cv")
    tempfile.rewind
    text_file = Rack::Test::UploadedFile.new(tempfile.path, "text/plain", original_filename: "cv.txt")

    patch upload_cv_onboarding_path,
          params: { cv_file: text_file },
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    expect(response).to have_http_status(422)
    expect(profile.candidate_documents.reload).to be_empty
    expect(CandidateDocument.where(candidate_profile: profile)).to be_empty
  ensure
    tempfile.close!
  end

  it "renders validation errors rather than completing an invalid profile" do
    patch complete_profile_onboarding_path, params: { candidate_profile: { first_name: "" } }
    expect(response).to have_http_status(422)
    expect(profile.reload).to be_profile_review
  end

  it "completes a valid profile with skills, nested records, consent, and recruiter notification" do
    create(:user, role: :recruiter, email: "recruiter@example.com", skip_candidate_profile_creation: true)

    expect {
      patch complete_profile_onboarding_path, params: complete_profile_params
    }.to have_enqueued_mail(CandidateProfileMailer, :submitted_notification)

    expect(response).to redirect_to(onboarding_path)
    expect(response).to have_http_status(:see_other)
    follow_redirect!
    expect(response.media_type).to eq(Mime[:html])
    expect(response.body).to include("You’re all set")

    profile.reload
    expect(profile).to be_completed
    expect(profile.consent_given_at).to be_present
    expect(profile.preferred_regions).to contain_exactly("Amsterdam", "Utrecht")
    expect(profile.transport_types).to contain_exactly("bike", "public_transport")
    expect(profile.skills).to contain_exactly(skill)
    expect(profile.languages).to contain_exactly(language)
    expect(profile.educations.map(&:course)).to include("Dentistry")
    expect(profile.work_experiences.map(&:company_name)).to include("Smile Clinic")
  end

  it "does not treat submitted skill ids as CandidateSkill primary keys" do
    create(:user, role: :admin, email: "admin@example.com", skip_candidate_profile_creation: true)
    orphan_skill_id = skill.id + 10_000

    expect {
      patch complete_profile_onboarding_path,
            params: complete_profile_params(skill_ids: [ "", skill.id ])
    }.not_to raise_error

    expect(profile.reload.skills).to contain_exactly(skill)

    expect {
      CandidateSkill.find(orphan_skill_id)
    }.to raise_error(ActiveRecord::RecordNotFound)
  end

  it "requires authentication" do
    sign_out user
    get onboarding_path
    expect(response).to redirect_to(new_user_session_path)
  end
end

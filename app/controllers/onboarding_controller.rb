# app/controllers/onboarding_controller.rb
class OnboardingController < ApplicationController
  before_action :require_candidate
  before_action :set_profile

  def show
    prepare_nested_builds
  end

  # Polled while a CV is pending/processing. Kept separate from #show so Turbo
  # redirects after PATCH never accidentally receive a turbo-stream response
  # for the full onboarding page.
  def parsing_status
    document = @profile.candidate_documents.order(created_at: :desc).first
    render turbo_stream: turbo_stream.replace(
      "upload_panel",
      partial: "onboarding/processing",
      locals: { document: document }
    )
  end

  def upload_cv
    document = @profile.candidate_documents.build(document_type: :cv)
    document.file.attach(params.require(:cv_file))

    unless document.save
      return render turbo_stream: turbo_stream.replace(
        "upload_errors",
        partial: "onboarding/upload_errors", locals: { document: document }
      ), status: :unprocessable_entity
    end

    document.update!(
      original_filename: document.file.filename.to_s,
      content_type: document.file.content_type,
      file_size: document.file.byte_size,
      parsing_status: :pending
    )

    ParseCandidateCvJob.perform_later(document.id)
    @profile.update!(onboarding_step: :cv_upload)

    render turbo_stream: turbo_stream.replace(
      "upload_panel",
      partial: "onboarding/processing", locals: { document: document }
    )
  end

  def skip_parsing
    @profile.update!(onboarding_step: :profile_review)
    redirect_to onboarding_path, status: :see_other
  end

  def show_cv_upload
    @profile.update!(onboarding_step: :cv_upload)
    redirect_to onboarding_path, status: :see_other
  end

  def review_profile
    @profile.update!(onboarding_step: :profile_review)
    redirect_to onboarding_path, status: :see_other
  end

  def complete_profile
    @profile.assign_attributes(profile_params)

    if @profile.consent_given_at.blank? && params[:consent].present?
      @profile.consent_given_at = Time.current
    end

    if @profile.save(context: :complete_profile)
      @profile.update!(onboarding_step: :completed)
      CandidateProfileMailer.submitted_notification(@profile).deliver_later
      redirect_to onboarding_path, notice: "Profile saved successfully.", status: :see_other
    else
      @profile.update_column(:onboarding_step, CandidateProfile.onboarding_steps[:profile_review])
      prepare_nested_builds
      render :show, status: :unprocessable_entity
    end
  end

  private

  def require_candidate
    redirect_to root_path, alert: "Not authorized" unless current_user.candidate?
  end

  def set_profile
    @profile = current_user.candidate_profile
  end

  def prepare_nested_builds
    @profile.educations.build if @profile.educations.empty?
    @profile.work_experiences.build if @profile.work_experiences.empty?
    @profile.candidate_languages.build if @profile.candidate_languages.empty?
  end

  def profile_params
    permitted = params
      .require(:candidate_profile)
      .permit(
        :first_name, :last_name, :email, :phone, :city, :country,
        :desired_job_function, :max_travel_time, :search_status, :reason_for_looking,
        :desired_gross_salary, :desired_percentage, :average_daily_revenue,
        :big_status, :big_number, :years_experience,
        :available_from, :notice_period, :motivation, :internal_notes,
        :professional_summary,
        preferred_regions: [], transport_types: [], employment_types: [],
        available_days: [],
        educations_attributes: [ :id, :institution, :course, :city_country, :level, :start_date, :end_date, :_destroy ],
        work_experiences_attributes: [ :id, :job_title, :company_name, :responsibilities, :start_date, :end_date, :current_job, :_destroy ],
        candidate_languages_attributes: [ :id, :language_id, :level, :_destroy ],
        skill_ids: [],
    )
    permitted[:preferred_regions] = Array(permitted[:preferred_regions]).flat_map { |region| region.to_s.split(",") }.map(&:strip).reject(&:blank?)
    permitted
  end
end

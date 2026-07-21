# app/controllers/admin/candidate_profiles_controller.rb
module Admin
  class CandidateProfilesController < ApplicationController
    before_action :require_staff

    def index
      @pagy, @profiles = pagy(CandidateProfile.where(onboarding_step: :completed).order(created_at: :desc))
    end

    def show
      @profile = CandidateProfile.find(params[:id])
      authorize @profile.candidate_documents.first if @profile.candidate_documents.any?
    end

    private

    def require_staff
      redirect_to root_path, alert: "Not authorized" unless current_user.recruiter? || current_user.admin?
    end
  end
end
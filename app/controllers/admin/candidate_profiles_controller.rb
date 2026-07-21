# app/controllers/admin/candidate_profiles_controller.rb
module Admin
  class CandidateProfilesController < ApplicationController
    before_action :require_staff

    def index
      authorize CandidateProfile
      @profiles = CandidateProfile.completed.order(created_at: :desc)
    end

    def show
      @profile = CandidateProfile.find(params[:id])
      authorize @profile
    end

    private

    def require_staff
      redirect_to root_path, alert: "Not authorized" unless current_user.staff?
    end
  end
end

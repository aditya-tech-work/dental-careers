class CandidateDocumentPolicy < ApplicationPolicy
  def show?
    owner? || staff?
  end

  def download?
    show?
  end

  private

  def owner?
    record.candidate_profile.user_id == user.id
  end

  def staff?
    user.recruiter? || user.admin?
  end
end

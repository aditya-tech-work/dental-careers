class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :candidate_profile, dependent: :destroy

  attr_accessor :skip_candidate_profile_creation

  enum :role, { candidate: 0, recruiter: 1, admin: 2 }

  after_create :build_candidate_profile_if_candidate

  private

  def build_candidate_profile_if_candidate
    # A profile is deliberately a draft when an account is created.  Devise only
    # owns account credentials; the candidate completes the required profile
    # fields during onboarding.
    build_candidate_profile(email: email).save!(validate: false) if candidate? && !skip_candidate_profile_creation
  end
end

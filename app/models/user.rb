# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :candidate_profile, dependent: :destroy

  attr_accessor :skip_candidate_profile_creation

  enum :role, { candidate: 0, recruiter: 1, admin: 2 }

  scope :staff, -> { where(role: [ :recruiter, :admin ]) }

  after_create :build_candidate_profile_if_candidate

  def staff?
    recruiter? || admin?
  end

  private

  def build_candidate_profile_if_candidate
    # A profile is deliberately a draft when an account is created.  Devise only
    # owns account credentials; the candidate completes the required profile
    # fields during onboarding.
    build_candidate_profile(email: email).save!(validate: false) if candidate? && !skip_candidate_profile_creation
  end
end

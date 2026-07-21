class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :candidate_profile, dependent: :destroy

  enum :role, { candidate: 0, recruiter: 1, admin: 2 }

  after_create :build_candidate_profile_if_candidate

  private

  def build_candidate_profile_if_candidate
    create_candidate_profile! if candidate?
  end
end
class Skill < ApplicationRecord
  has_many :candidate_skills, dependent: :destroy
  has_many :candidate_profiles, through: :candidate_skills

  validates :name, presence: true, uniqueness: { scope: :function_group }
end

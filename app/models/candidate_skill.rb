class CandidateSkill < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :skill, optional: true # optional: true because CV-detected unknown skills store only freetext_suggestion

  enum :source, { manual: 0, cv_extracted: 1 }, prefix: true

  validate :skill_or_freetext_present

  private

  def skill_or_freetext_present
    errors.add(:base, "must have a skill or a freetext suggestion") if skill_id.blank? && freetext_suggestion.blank?
  end
end

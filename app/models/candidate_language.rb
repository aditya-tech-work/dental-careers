class CandidateLanguage < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :language

  enum :source, { manual: 0, cv_extracted: 1 }, prefix: true

  # level is free text like "B2", "fluent", "native" per PRD — not a fixed enum,
  # since CVs express this inconsistently and we don't want to lose data
  validates :level, presence: true
end
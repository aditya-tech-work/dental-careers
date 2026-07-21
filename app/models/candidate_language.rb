class CandidateLanguage < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :language

  enum :source, { manual: 0, cv_extracted: 1 }, prefix: true

  # Level is optional: candidates may know a language without having a CEFR
  # level or a consistent label for it.
end

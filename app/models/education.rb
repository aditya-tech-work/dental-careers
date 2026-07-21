class Education < ApplicationRecord
  belongs_to :candidate_profile

  enum :level, { mbo: 0, hbo: 1, bachelor: 2, master: 3, doctor: 4, course: 5 }
  enum :source, { manual: 0, cv_extracted: 1 }, prefix: true

  validates :course, presence: true
end

class WorkExperience < ApplicationRecord
  belongs_to :candidate_profile

  enum :source, { manual: 0, cv_extracted: 1 }, prefix: true

  validates :job_title, :company_name, presence: true
  validate :end_date_after_start_date

  private

  def end_date_after_start_date
    return if current_job? || start_date.blank? || end_date.blank?
    errors.add(:end_date, "must be after start date") if end_date < start_date
  end
end

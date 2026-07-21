class CandidateProfile < ApplicationRecord
  belongs_to :user

  has_many :candidate_documents, dependent: :destroy
  has_many :educations, dependent: :destroy
  has_many :work_experiences, dependent: :destroy
  has_many :candidate_skills, dependent: :destroy
  has_many :skills, through: :candidate_skills
  has_many :candidate_languages, dependent: :destroy
  has_many :languages, through: :candidate_languages

  accepts_nested_attributes_for :educations, allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :work_experiences, allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :candidate_languages, allow_destroy: true, reject_if: :all_blank

  enum :search_status, { active: 0, passive: 1, inactive: 2 }
  enum :big_status, { not_applicable: 0, big_registered: 1, in_progress: 2, under_supervision: 3 }
  enum :onboarding_step, { cv_upload: 0, profile_review: 1, completed: 2 }

  JOB_FUNCTIONS = %w[
    general_dentist dental_hygienist dental_assistant prevention_assistant
    paro_prevention_assistant orthodontic_assistant front_office_receptionist
    practice_manager dental_technician specialist
  ].freeze

  TRANSPORT_TYPES = %w[bike scooter public_transport car].freeze
  EMPLOYMENT_TYPES = %w[employed self_employed freelance percentage_based].freeze

  BIG_REQUIRED_FUNCTIONS = %w[general_dentist dental_hygienist specialist].freeze

  WORKING_DAYS = %w[monday tuesday wednesday thursday friday saturday sunday].freeze

  validates :first_name, :last_name, :city, :years_experience, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true
  validates :desired_job_function, inclusion: { in: JOB_FUNCTIONS }, allow_blank: true
  validates :max_travel_time, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :desired_percentage, numericality: { in: 0..100 }, allow_nil: true
  validates :years_experience, numericality: { greater_than_or_equal_to: 0 }
  validates :big_number, presence: true, if: -> { big_status == "big_registered" }

  validate :phone_format_valid
  validate :salary_or_percentage_required_when_relevant
  validate :preferred_regions_present, on: :complete_profile
  validate :working_days_present, on: :complete_profile
  validate :available_days_present, on: :complete_profile

  # in CandidateProfile, alongside existing constants
  def self.job_function_options
    JOB_FUNCTIONS.map { |f| [f.titleize, f] }
  end

  def self.employment_type_options
    EMPLOYMENT_TYPES.map { |e| [e.titleize, e] }
  end

  def self.transport_type_options
    TRANSPORT_TYPES.map { |t| [t.titleize, t] }
  end

  def big_relevant?
    BIG_REQUIRED_FUNCTIONS.include?(desired_job_function)
  end

  def salary_relevant?
    Array(employment_types).include?("employed")
  end

  def percentage_relevant?
    (Array(employment_types) & %w[self_employed freelance percentage_based]).any?
  end

  private

  def phone_format_valid
    return if phone.blank?
    parsed = Phonelib.parse(phone)
    errors.add(:phone, "is not a valid phone number") unless parsed.valid?
  end

  def salary_or_percentage_required_when_relevant
    errors.add(:desired_gross_salary, "can't be blank") if salary_relevant? && desired_gross_salary.blank?
    errors.add(:desired_percentage, "can't be blank") if percentage_relevant? && desired_percentage.blank?
  end

  def preferred_regions_present
    errors.add(:preferred_regions, "must have at least one") if Array(preferred_regions).empty?
  end

  def working_days_present
    # availability is on a separate concern below if you split it out later;
    # kept here if you added available_days as a column
  end

  def available_days_present
    errors.add(:available_days, "must have at least one") if Array(available_days).empty?
  end
end
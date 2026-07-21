# app/services/candidate_profile_prefill_service.rb
class CandidateProfilePrefillService
  def initialize(profile, structured_data)
    @profile = profile
    @data = structured_data
  end

  def call
    ActiveRecord::Base.transaction do
      prefill_personal_details
      prefill_languages
      prefill_educations
      prefill_work_experiences
      prefill_skills
    end
  end

  private

  def prefill_personal_details
    %i[first_name last_name email phone city country professional_summary years_experience].each do |field|
      value = @data[field]
      next if value.blank?
      next unless fillable?(field)

      @profile[field] = value
    end

    if @data[:desired_job_function].present? && CandidateProfile::JOB_FUNCTIONS.include?(@data[:desired_job_function])
      @profile.desired_job_function ||= @data[:desired_job_function]
    end

    if @data[:big_number].present?
      @profile.big_number ||= @data[:big_number]
      @profile.big_status ||= :big_registered
    end

    @profile.save!(validate: false) # step 1 must never block on incomplete data
  end

  def fillable?(field)
    current = @profile[field]
    return true if current.blank?
    # Draft profiles default years_experience to 0, which is not a real CV value yet.
    field == :years_experience && current.to_d.zero?
  end

  def prefill_languages
    Array(@data[:languages]).each do |lang|
      next if lang[:name].blank?
      language = Language.find_or_create_by!(name: lang[:name].strip.titleize)
      next if @profile.candidate_languages.exists?(language: language)

      @profile.candidate_languages.create!(
        language: language, level: lang[:level].presence || "unspecified", source: :cv_extracted
      )
    end
  end

  def prefill_educations
    Array(@data[:educations]).each do |edu|
      next if edu[:course].blank?
      @profile.educations.create!(
        institution: edu[:institution], course: edu[:course], city_country: edu[:city_country],
        level: normalize_level(edu[:level]), start_date: parse_date(edu[:start_date]),
        end_date: parse_date(edu[:end_date]), source: :cv_extracted
      )
    end
  end

  def prefill_work_experiences
    Array(@data[:work_experiences]).each do |exp|
      next if exp[:job_title].blank? || exp[:company_name].blank?
      @profile.work_experiences.create!(
        job_title: exp[:job_title], company_name: exp[:company_name],
        responsibilities: exp[:responsibilities], start_date: parse_date(exp[:start_date]),
        end_date: parse_date(exp[:end_date]), current_job: exp[:current_job] || false,
        source: :cv_extracted
      )
    end
  end

  def prefill_skills
    Array(@data[:skills]).each do |name|
      next if name.blank?
      matched = Skill.where("lower(name) = ?", name.strip.downcase).first

      if matched
        next if @profile.candidate_skills.exists?(skill: matched)
        @profile.candidate_skills.create!(skill: matched, source: :cv_extracted)
      else
        @profile.candidate_skills.create!(freetext_suggestion: name.strip, source: :cv_extracted)
      end
    end
  end

  def normalize_level(level_str)
    return nil if level_str.blank?
    Education.levels.keys.find { |k| level_str.downcase.include?(k) }
  end

  def parse_date(str)
    return nil if str.blank?
    Date.parse(str)
  rescue Date::Error
    nil
  end
end

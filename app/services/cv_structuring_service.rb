require "json"
require "net/http"
require "timeout"

class CvStructuringService
  class StructuringFailed < StandardError; end

  def initialize(raw_text)
    @raw_text = raw_text
  end

  def call
    return fallback_data unless api_key.present?

    response = Net::HTTP.start("api.anthropic.com", 443, use_ssl: true, open_timeout: 10, read_timeout: 45) do |http|
      request = Net::HTTP::Post.new("/v1/messages")
      request["content-type"] = "application/json"
      request["x-api-key"] = api_key
      request["anthropic-version"] = "2023-06-01"
      request.body = {
        model: ENV.fetch("ANTHROPIC_MODEL", "claude-sonnet-4-6"),
        max_tokens: 2_500,
        system: instructions,
        messages: [ { role: "user", content: @raw_text.truncate(20_000) } ]
      }.to_json
      http.request(request)
    end

    raise StructuringFailed, "AI parsing returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    text = JSON.parse(response.body).dig("content", 0, "text").to_s
    JSON.parse(text.delete_prefix("```json").delete_prefix("```").delete_suffix("```").strip).with_indifferent_access
  rescue JSON::ParserError, SocketError, Timeout::Error, Net::OpenTimeout, Net::ReadTimeout => e
    raise StructuringFailed, e.message
  end

  private

  def api_key
    ENV["ANTHROPIC_API_KEY"].presence || Rails.application.credentials.dig(:anthropic, :api_key)
  end

  def instructions
    <<~PROMPT
      Extract structured data from this dental candidate CV. Return only valid JSON.
      Never invent a value. Use null or [] when the CV does not clearly contain it.
      Support Dutch and English. Job function must be one of: #{CandidateProfile::JOB_FUNCTIONS.join(", ")}.
      Use exactly this JSON shape:
      {"first_name":null,"last_name":null,"email":null,"phone":null,"city":null,"country":null,"languages":[{"name":"","level":null}],"desired_job_function":null,"years_experience":null,"big_number":null,"big_status":null,"professional_summary":null,"educations":[{"institution":null,"course":"","city_country":null,"level":null,"start_date":null,"end_date":null}],"work_experiences":[{"job_title":"","company_name":"","responsibilities":null,"start_date":null,"end_date":null,"current_job":false}],"skills":[]}
    PROMPT
  end

  def fallback_data
    lines = @raw_text.lines.map(&:strip).reject(&:blank?)
    first_name, last_name = lines.first.to_s.split(/\s+/, 2)
    {
      first_name: first_name.presence,
      last_name: last_name.presence,
      email: @raw_text[/\b[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}\b/],
      phone: @raw_text[/\+?[\d][\d\s().-]{7,}\d/],
      desired_job_function: CandidateProfile::JOB_FUNCTIONS.find { |function| @raw_text.downcase.include?(function.tr("_", " ")) },
      languages: %w[dutch english german french].filter_map { |language| { name: language, level: nil } if @raw_text.match?(/\b#{language}\b/i) },
      skills: Skill.pluck(:name).select { |skill| @raw_text.match?(/\b#{Regexp.escape(skill)}\b/i) },
      educations: [], work_experiences: [], years_experience: nil
    }.with_indifferent_access
  end
end

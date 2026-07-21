# app/services/cv_structuring_service.rb
class CvStructuringService
  class StructuringFailed < StandardError; end

  SCHEMA_INSTRUCTIONS = <<~PROMPT
    You extract structured candidate data from a dental-industry CV's raw text.
    Return ONLY valid JSON, no prose, no markdown fences, matching exactly this shape:

    {
      "first_name": string|null, "last_name": string|null, "email": string|null,
      "phone": string|null, "city": string|null, "country": string|null,
      "languages": [{"name": string, "level": string|null}],
      "desired_job_function": string|null,
      "years_experience": number|null,
      "big_number": string|null, "big_status": string|null,
      "professional_summary": string|null,
      "educations": [{"institution": string|null, "course": string, "city_country": string|null, "level": string|null, "start_date": string|null, "end_date": string|null}],
      "work_experiences": [{"job_title": string, "company_name": string, "responsibilities": string|null, "start_date": string|null, "end_date": string|null, "current_job": boolean}],
      "skills": [string]
    }

    Rules:
    - Never invent data. If a field is not clearly present in the text, use null (or empty array).
    - desired_job_function must be one of: #{CandidateProfile::JOB_FUNCTIONS.join(', ')}, or null if unclear.
    - Dates as YYYY-MM-DD if a full date is available, else YYYY-MM if only month/year, else null.
    - Support CVs written in Dutch or English.
  PROMPT

  def initialize(raw_text)
    @raw_text = raw_text
  end

  def call
    response = client.post("/v1/messages") do |req|
      req.headers["content-type"] = "application/json"
      req.headers["x-api-key"] = Rails.application.credentials.dig(:anthropic, :api_key)
      req.headers["anthropic-version"] = "2023-06-01"
      req.body = {
        model: "claude-sonnet-4-6",
        max_tokens: 2000,
        system: SCHEMA_INSTRUCTIONS,
        messages: [{ role: "user", content: @raw_text.truncate(15_000) }]
      }.to_json
    end

    raise StructuringFailed, "AI API returned #{response.status}" unless response.success?

    text_block = JSON.parse(response.body).dig("content", 0, "text")
    JSON.parse(text_block).with_indifferent_access
  rescue JSON::ParserError, Faraday::Error => e
    raise StructuringFailed, e.message
  end

  private

  def client
    Faraday.new(url: "https://api.anthropic.com") { |f| f.adapter Faraday.default_adapter }
  end
end
# app/jobs/parse_candidate_cv_job.rb
class ParseCandidateCvJob < ApplicationJob
  queue_as :default
  retry_on Faraday::TimeoutError, wait: 5.seconds, attempts: 2

  def perform(candidate_document_id)
    document = CandidateDocument.find(candidate_document_id)
    document.update!(parsing_status: :processing)
    broadcast_status(document)

    raw_text = CvTextExtractor.new(document).call
    structured = CvStructuringService.new(raw_text).call

    document.update!(parsing_status: :completed, parsed_at: Time.current, parser_raw_output: structured)
    CandidateProfilePrefillService.new(document.candidate_profile, structured).call

    broadcast_status(document)
  rescue CvTextExtractor::UnsupportedFormat, CvTextExtractor::ExtractionFailed,
         CvStructuringService::StructuringFailed => e
    Rails.logger.warn("[ParseCandidateCvJob] failed for document=#{candidate_document_id}: #{e.message}")
    document&.update!(parsing_status: :failed)
    broadcast_status(document)
  rescue StandardError => e
    Rails.logger.error("[ParseCandidateCvJob] unexpected error: #{e.class} #{e.message}")
    document&.update!(parsing_status: :failed)
    broadcast_status(document)
    raise # let Solid Queue log/retry unexpected errors; the known ones above are not retried
  end

  private

  def broadcast_status(document)
    Turbo::StreamsChannel.broadcast_replace_to(
      "candidate_document_#{document.id}",
      target: "upload_panel",
      partial: "onboarding/processing",
      locals: { document: document }
    )
  end
end
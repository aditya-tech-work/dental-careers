class CandidateDocument < ApplicationRecord
  belongs_to :candidate_profile
  has_one_attached :file

  enum :document_type, { cv: 0 }
  enum :parsing_status, { pending: 0, processing: 1, completed: 2, failed: 3 }

  ALLOWED_CONTENT_TYPES = %w[
    application/pdf
    application/vnd.openxmlformats-officedocument.wordprocessingml.document
    application/msword
  ].freeze

  MAX_FILE_SIZE = ENV.fetch("MAX_CV_SIZE_MB", "25").to_i.megabytes

  validate :acceptable_file

  private

  def acceptable_file
    return unless file.attached?

    unless file.content_type.in?(ALLOWED_CONTENT_TYPES)
      errors.add(:file, "must be a PDF, DOC, or DOCX")
    end

    if file.byte_size > MAX_FILE_SIZE
      errors.add(:file, "must be smaller than #{MAX_FILE_SIZE / 1.megabyte} MB")
    end
  end
end

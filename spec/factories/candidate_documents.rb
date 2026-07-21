FactoryBot.define do
  factory :candidate_document do
    candidate_profile
    document_type { :cv }
    original_filename { "cv.pdf" }
    content_type { "application/pdf" }
    file_size { 1 }
    parsed_at { "2026-07-21 14:09:21" }
    parsing_status { :pending }
    parser_raw_output { {} }
  end
end

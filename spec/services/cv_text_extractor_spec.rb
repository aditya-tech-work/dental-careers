# spec/services/cv_text_extractor_spec.rb
require "rails_helper"

RSpec.describe CvTextExtractor do
  let(:profile) { create(:candidate_profile) }

  it "raises ExtractionFailed for a PDF with no extractable text" do
    document = build_document_with_blank_pdf(profile)
    expect { described_class.new(document).call }.to raise_error(CvTextExtractor::ExtractionFailed)
  end

  it "raises UnsupportedFormat for legacy .doc" do
    document = build_document_with_doc(profile)
    expect { described_class.new(document).call }.to raise_error(CvTextExtractor::UnsupportedFormat)
  end
end
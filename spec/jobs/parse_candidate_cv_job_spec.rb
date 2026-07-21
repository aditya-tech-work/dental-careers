# spec/jobs/parse_candidate_cv_job_spec.rb
require "rails_helper"

RSpec.describe ParseCandidateCvJob do
  it "marks document failed and does not raise when extraction fails" do
    document = create(:candidate_document, :with_unparseable_pdf)
    allow(CvTextExtractor).to receive(:new).and_raise(CvTextExtractor::ExtractionFailed, "empty")

    expect { described_class.perform_now(document.id) }.not_to raise_error
    expect(document.reload.parsing_status).to eq("failed")
  end
end
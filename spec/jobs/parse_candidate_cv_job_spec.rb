require "rails_helper"

RSpec.describe ParseCandidateCvJob, type: :job do
  let(:profile) { create(:user).candidate_profile }
  let(:document) do
    create(:candidate_document, candidate_profile: profile, parsing_status: :pending).tap do |doc|
      doc.file.attach(io: StringIO.new("%PDF-1.4"), filename: "cv.pdf", content_type: "application/pdf")
    end
  end

  before do
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
  end

  it "marks the document completed and prefills the profile on success" do
    structured = {
      first_name: "Ava",
      last_name: "Jansen",
      city: "Amsterdam",
      skills: []
    }

    expect(CvTextExtractor).to receive(:new).with(document).and_return(instance_double(CvTextExtractor, call: "raw"))
    expect(CvStructuringService).to receive(:new).with("raw").and_return(instance_double(CvStructuringService, call: structured))
    expect(CandidateProfilePrefillService).to receive(:new).with(profile, structured).and_return(instance_double(CandidateProfilePrefillService, call: true))

    described_class.perform_now(document.id)

    expect(document.reload).to be_completed
    expect(document.parsed_at).to be_present
    expect(document.parser_raw_output).to include("first_name" => "Ava")
  end

  it "marks the document failed when extraction fails" do
    expect(CvTextExtractor).to receive(:new).and_return(
      instance_double(CvTextExtractor).tap do |extractor|
        allow(extractor).to receive(:call).and_raise(CvTextExtractor::ExtractionFailed, "unreadable")
      end
    )

    described_class.perform_now(document.id)
    expect(document.reload).to be_failed
  end
end

require "rails_helper"

RSpec.describe CandidateDocument, type: :model do
  subject(:document) { build(:candidate_document) }

  it { is_expected.to belong_to(:candidate_profile) }

  it "accepts PDF, DOC, and DOCX uploads within the configured size limit" do
    document.file.attach(
      io: StringIO.new("%PDF-1.4"),
      filename: "cv.pdf",
      content_type: "application/pdf"
    )
    expect(document).to be_valid
  end

  it "rejects unsupported content types" do
    document.file.attach(io: StringIO.new("text"), filename: "cv.txt", content_type: "text/plain")
    expect(document).not_to be_valid
    expect(document.errors[:file]).to include("must be a PDF, DOC, or DOCX")
  end

  it "rejects files larger than the configured maximum" do
    stub_const("CandidateDocument::MAX_FILE_SIZE", 10.bytes)
    document.file.attach(
      io: StringIO.new("0123456789ABCDEF"),
      filename: "cv.pdf",
      content_type: "application/pdf"
    )
    expect(document).not_to be_valid
    expect(document.errors[:file].join).to match(/smaller than/i)
  end
end

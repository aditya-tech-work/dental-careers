require "rails_helper"

RSpec.describe CvTextExtractor do
  let(:profile) { create(:user).candidate_profile }
  let(:document) { create(:candidate_document, candidate_profile: profile) }

  def attach(content_type:, filename:, body: "content")
    document.file.attach(io: StringIO.new(body), filename: filename, content_type: content_type)
    document
  end

  it "extracts text from a PDF via pdftotext" do
    attach(content_type: "application/pdf", filename: "cv.pdf")
    status = instance_double(Process::Status, success?: true)
    expect(Open3).to receive(:capture2e).with("pdftotext", "-layout", kind_of(String), "-")
      .and_return([ "Ava Jansen\nDentist", status ])

    expect(described_class.new(document).call).to include("Ava Jansen")
  end

  it "extracts text from a DOCX via unzipped document XML" do
    attach(
      content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
      filename: "cv.docx"
    )
    status = instance_double(Process::Status, success?: true)
    expect(Open3).to receive(:capture2e).with("unzip", "-p", kind_of(String), "word/document.xml")
      .and_return([ "<w:t>Dental hygienist</w:t>", status ])

    expect(described_class.new(document).call).to include("Dental hygienist")
  end

  it "raises when the content type is unsupported" do
    attach(content_type: "application/pdf", filename: "cv.pdf")
    allow(document.file.blob).to receive(:content_type).and_return("text/plain")

    expect { described_class.new(document).call }.to raise_error(CvTextExtractor::UnsupportedFormat)
  end

  it "raises when PDF extraction produces no text" do
    attach(content_type: "application/pdf", filename: "cv.pdf")
    status = instance_double(Process::Status, success?: true)
    allow(Open3).to receive(:capture2e).and_return([ "   ", status ])

    expect { described_class.new(document).call }.to raise_error(CvTextExtractor::ExtractionFailed)
  end
end

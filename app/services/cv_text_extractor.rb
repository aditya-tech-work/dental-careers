# app/services/cv_text_extractor.rb
class CvTextExtractor
  class UnsupportedFormat < StandardError; end
  class ExtractionFailed < StandardError; end

  def initialize(candidate_document)
    @document = candidate_document
  end

  def call
    blob = @document.file.blob
    tempfile = download_to_tempfile(blob)

    case blob.content_type
    when "application/pdf"
      extract_pdf(tempfile.path)
    when "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      extract_docx(tempfile.path)
    when "application/msword"
      raise UnsupportedFormat, "Legacy .doc files aren't supported yet — ask candidate to upload PDF or DOCX"
    else
      raise UnsupportedFormat, "Unsupported content type: #{blob.content_type}"
    end
  ensure
    tempfile&.close
    tempfile&.unlink
  end

  private

  def download_to_tempfile(blob)
    file = Tempfile.new(["cv", extension_for(blob.content_type)], binmode: true)
    blob.download { |chunk| file.write(chunk) }
    file.rewind
    file
  end

  def extension_for(content_type)
    { "application/pdf" => ".pdf",
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" => ".docx" }[content_type] || ""
  end

  def extract_pdf(path)
    reader = PDF::Reader.new(path)
    text = reader.pages.map(&:text).join("\n")
    raise ExtractionFailed, "PDF produced no extractable text (likely a scanned image)" if text.strip.blank?
    text
  rescue PDF::Reader::MalformedPDFError, PDF::Reader::UnsupportedFeatureError => e
    raise ExtractionFailed, e.message
  end

  def extract_docx(path)
    doc = Docx::Document.open(path)
    text = doc.paragraphs.map(&:text).join("\n")
    raise ExtractionFailed, "DOCX produced no extractable text" if text.strip.blank?
    text
  rescue Zip::Error => e
    raise ExtractionFailed, "File is not a valid DOCX: #{e.message}"
  end
end
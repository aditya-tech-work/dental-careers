# app/services/cv_text_extractor.rb
require "open3"
require "tmpdir"
require "cgi"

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
      extract_doc(tempfile.path)
    else
      raise UnsupportedFormat, "Unsupported content type: #{blob.content_type}"
    end
  ensure
    tempfile&.close
    tempfile&.unlink
  end

  private

  def download_to_tempfile(blob)
    file = Tempfile.new([ "cv", extension_for(blob.content_type) ], binmode: true)
    blob.download { |chunk| file.write(chunk) }
    file.rewind
    file
  end

  def extension_for(content_type)
    { "application/pdf" => ".pdf",
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" => ".docx" }[content_type] || ""
  end

  def extract_pdf(path)
    text, status = Open3.capture2e("pdftotext", "-layout", path, "-")
    raise ExtractionFailed, "Unable to read this PDF" unless status.success?
    raise ExtractionFailed, "PDF produced no extractable text (likely a scanned image)" if text.strip.blank?
    text
  end

  def extract_docx(path)
    xml, status = Open3.capture2e("unzip", "-p", path, "word/document.xml")
    raise ExtractionFailed, "File is not a valid DOCX" unless status.success?
    text = CGI.unescapeHTML(xml.gsub(/<w:tab[^>]*\/>/, "\t").gsub(/<w:br[^>]*\/>/, "\n").gsub(/<[^>]+>/, " ")).squeeze(" ")
    raise ExtractionFailed, "DOCX produced no extractable text" if text.strip.blank?
    text
  end

  def extract_doc(path)
    Dir.mktmpdir("candidate-cv") do |directory|
      output, status = Open3.capture2e("libreoffice", "--headless", "--convert-to", "txt:Text", "--outdir", directory, path)
      raise ExtractionFailed, "Unable to read this DOC file" unless status.success?
      converted = Dir.glob(File.join(directory, "*.txt")).first
      text = converted && File.read(converted)
      raise ExtractionFailed, "DOC produced no extractable text" if text.blank?
      text
    end
  end
end

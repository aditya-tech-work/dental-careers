# app/controllers/candidate_documents_controller.rb
class CandidateDocumentsController < ApplicationController
  before_action :set_document

  def download
    authorize @document

    unless @document.file.attached?
      redirect_to root_path, alert: "CV not available."
      return
    end

    # Stream through this authenticated endpoint so CVs are never exposed via a
    # long-lived public Active Storage URL.
    send_data @document.file.download,
              filename: download_filename,
              type: @document.file.content_type,
              disposition: :attachment
  end

  private

  def set_document
    @document = CandidateDocument.find(params[:id])
  end

  def download_filename
    @document.original_filename.presence || @document.file.filename.to_s
  end
end

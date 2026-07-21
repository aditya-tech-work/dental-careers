# app/controllers/candidate_documents_controller.rb
class CandidateDocumentsController < ApplicationController
  before_action :set_document

  def download
    authorize @document
    redirect_to rails_blob_path(@document.file, disposition: "attachment")
  end

  private

  def set_document
    @document = CandidateDocument.find(params[:id])
  end
end

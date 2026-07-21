class CreateCandidateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_documents do |t|
      t.references :candidate_profile, null: false, foreign_key: true
      t.integer :document_type, null: false, default: 0
      t.string :original_filename
      t.string :content_type
      t.integer :file_size
      t.datetime :parsed_at
      t.integer :parsing_status, default: 0, null: false
      t.jsonb :parser_raw_output, default: {}

      t.timestamps
    end
  end
end

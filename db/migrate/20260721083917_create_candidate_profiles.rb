class CreateCandidateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_profiles do |t|
      t.references :user, null: false, foreign_key: true

      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :email, null: false
      t.string :phone, null: false
      t.string :city, null: false
      t.string :country

      t.string :desired_job_function
      t.string :preferred_regions, array: true, default: []
      t.integer :max_travel_time
      t.string :transport_types, array: true, default: []
      t.integer :search_status
      t.text :reason_for_looking

      t.string :employment_types, array: true, default: []
      t.decimal :desired_gross_salary
      t.decimal :desired_percentage
      t.decimal :average_daily_revenue
      t.integer :big_status
      t.string :big_number

      t.decimal :years_experience, null: false, default: 0

      t.date :available_from
      t.string :notice_period

      t.text :motivation
      t.text :internal_notes
      t.text :professional_summary

      t.datetime :consent_given_at
      t.integer :onboarding_step, default: 0, null: false

      t.timestamps
    end

    add_index :candidate_profiles, :email, unique: true
  end
end

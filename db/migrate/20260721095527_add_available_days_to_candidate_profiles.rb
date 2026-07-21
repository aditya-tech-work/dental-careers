class AddAvailableDaysToCandidateProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :candidate_profiles, :available_days, :string, array: true, default: []
  end
end

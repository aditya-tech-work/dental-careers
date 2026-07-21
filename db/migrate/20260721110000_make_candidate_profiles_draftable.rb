class MakeCandidateProfilesDraftable < ActiveRecord::Migration[8.1]
  def change
    change_column_null :candidate_profiles, :first_name, true
    change_column_null :candidate_profiles, :last_name, true
    change_column_null :candidate_profiles, :email, true
    change_column_null :candidate_profiles, :phone, true
    change_column_null :candidate_profiles, :city, true
  end
end

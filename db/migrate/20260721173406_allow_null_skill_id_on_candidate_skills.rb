class AllowNullSkillIdOnCandidateSkills < ActiveRecord::Migration[8.1]
  def change
    change_column_null :candidate_skills, :skill_id, true
  end
end

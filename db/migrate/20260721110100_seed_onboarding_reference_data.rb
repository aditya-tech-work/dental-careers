class SeedOnboardingReferenceData < ActiveRecord::Migration[8.1]
  SKILLS = {
    "general_dentist" => [ "Endodontics", "Restorative dentistry", "Pediatric dentistry", "Surgery", "Aligners" ],
    "dental_hygienist" => [ "Periodontology", "Prevention", "Scaling", "Patient education" ],
    "dental_assistant" => [ "Chairside assistance", "Sterilization", "Orthodontics", "Prevention" ],
    "front_office_receptionist" => [ "Planning", "Phone handling", "Invoicing", "Patient communication" ],
    "practice_manager" => [ "Team management", "Scheduling", "HR", "Practice operations" ],
    "dental_technician" => [ "Prosthetics", "CAD/CAM", "Crown and bridge work" ]
  }.freeze

  def up
    %w[Dutch English German French].each { |name| Language.find_or_create_by!(name: name) }
    SKILLS.each { |group, names| names.each { |name| Skill.find_or_create_by!(function_group: group, name: name) } }
  end

  def down
    Skill.where(function_group: SKILLS.keys).delete_all
    Language.where(name: %w[Dutch English German French]).delete_all
  end
end

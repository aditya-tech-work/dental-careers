skills_by_function = {
  "general_dentist" => %w[Endodontics Restorative\ dentistry Pediatric\ dentistry Surgery Aligners],
  "dental_hygienist" => %w[Periodontology Prevention Scaling Patient\ education],
  "dental_assistant" => %w[Chairside\ assistance Sterilization Orthodontics Prevention],
  "front_office_receptionist" => %w[Planning Phone\ handling Invoicing Patient\ communication],
  "practice_manager" => %w[Team\ management Scheduling HR Practice\ operations],
  "dental_technician" => %w[Prosthetics CAD/CAM Crown\ and\ bridge\ work]
}

skills_by_function.each do |group, names|
  names.each { |name| Skill.find_or_create_by!(name: name, function_group: group) }
end

%w[Dutch English German French].each { |name| Language.find_or_create_by!(name: name) }

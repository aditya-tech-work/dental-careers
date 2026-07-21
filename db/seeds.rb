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

# Staff accounts are seeded — not created through public candidate signup.
[
  { email: "admin@dental.test", role: :admin },
  { email: "recruiter@dental.test", role: :recruiter }
].each do |attrs|
  user = User.find_or_initialize_by(email: attrs[:email])
  user.skip_candidate_profile_creation = true
  user.password = ENV.fetch("SEED_STAFF_PASSWORD", "password123")
  user.role = attrs[:role]
  user.save!
end

puts "Seeded staff accounts:"
puts "  admin@dental.test / #{ENV.fetch('SEED_STAFF_PASSWORD', 'password123')}"
puts "  recruiter@dental.test / #{ENV.fetch('SEED_STAFF_PASSWORD', 'password123')}"
puts "Candidates continue to register via /users/sign_up"

# app/mailers/candidate_profile_mailer.rb
class CandidateProfileMailer < ApplicationMailer
  def submitted_notification(profile)
    @profile = profile
    recipients = User.staff.order(:email).pluck(:email)
    return if recipients.empty?

    mail(
      to: recipients,
      subject: "New candidate profile submitted: #{profile.first_name} #{profile.last_name}"
    )
  end
end

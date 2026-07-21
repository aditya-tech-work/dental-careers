# app/helpers/onboarding_helper.rb
module OnboardingHelper
  def field_status_badge(record, field)
    return "" unless record.respond_to?(:source)

    if record.source_cv_extracted? && record[field].present?
      content_tag(:span, "Extracted from CV — please check", class: "text-xs text-amber-600 ml-2")
    elsif record[field].blank?
      content_tag(:span, "Missing", class: "text-xs text-red-500 ml-2")
    end
  end
end
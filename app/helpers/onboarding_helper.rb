module OnboardingHelper
  def field(form, attribute, label, type: :text, required: false, **options)
    input_method = { tel: :telephone_field }.fetch(type, "#{type}_field".to_sym)

    content_tag(:div, class: "field") do
      concat form.label(attribute, label)
      concat content_tag(:span, "Required") if required
      concat form.public_send(input_method, attribute, **options)
    end
  end
end

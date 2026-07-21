module OnboardingHelper
  def field(form, attribute, label, type: :text, required: false, **options)
    render FormFieldComponent.new(
      form: form,
      attribute: attribute,
      label: label,
      type: type,
      required: required,
      **options
    )
  end
end

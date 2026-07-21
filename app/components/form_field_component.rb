# frozen_string_literal: true

class FormFieldComponent < ApplicationComponent
  def initialize(form:, attribute:, label:, type: :text, required: false, **options)
    @form = form
    @attribute = attribute
    @label = label
    @type = type
    @required = required
    @options = options
  end

  private

  attr_reader :form, :attribute, :label, :type, :required, :options

  def input_method
    { tel: :telephone_field }.fetch(type, "#{type}_field".to_sym)
  end
end

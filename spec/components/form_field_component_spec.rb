require "rails_helper"

RSpec.describe FormFieldComponent, type: :component do
  let(:profile) { build(:candidate_profile) }
  let(:form) do
    ActionView::Helpers::FormBuilder.new(:candidate_profile, profile, vc_test_controller.view_context, {})
  end

  it "renders an asterisk marker for required fields instead of the word Required" do
    render_inline(described_class.new(form: form, attribute: :first_name, label: "First name", required: true))

    expect(page).to have_text("First name")
    expect(page).to have_css("span", text: "*")
    expect(page).not_to have_text("Required")
  end

  it "omits the asterisk for optional fields" do
    render_inline(described_class.new(form: form, attribute: :country, label: "Country", required: false))

    expect(page).to have_text("Country")
    expect(rendered_content).not_to include("<span>")
  end
end

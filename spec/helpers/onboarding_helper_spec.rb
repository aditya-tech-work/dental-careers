require "rails_helper"

RSpec.describe OnboardingHelper, type: :helper do
  let(:profile) { build(:candidate_profile) }
  let(:form) do
    ActionView::Helpers::FormBuilder.new(:candidate_profile, profile, helper, {})
  end

  it "renders an asterisk marker for required fields instead of the word Required" do
    html = helper.field(form, :first_name, "First name", required: true)

    expect(html).to include("*")
    expect(html).not_to include("Required")
    expect(html).to include("First name")
  end

  it "omits the asterisk for optional fields" do
    html = helper.field(form, :country, "Country", required: false)
    expect(html).not_to include("*")
  end
end

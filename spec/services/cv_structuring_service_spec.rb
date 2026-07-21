require "rails_helper"

RSpec.describe CvStructuringService do
  around do |example|
    previous_key = ENV.delete("ANTHROPIC_API_KEY")
    example.run
    ENV["ANTHROPIC_API_KEY"] = previous_key if previous_key
  end

  it "uses the safe fallback and does not invent absent fields without an API key" do
    allow(Skill).to receive(:pluck).with(:name).and_return([ "Sterilization" ])
    allow_any_instance_of(described_class).to receive(:api_key).and_return(nil)
    result = described_class.new("Ava Jansen\nava@example.com\n+31 20 123 4567\nSterilization").call

    expect(result[:email]).to eq("ava@example.com")
    expect(result[:phone]).to eq("+31 20 123 4567")
    expect(result[:skills]).to eq([ "Sterilization" ])
    expect(result[:country]).to be_nil
  end
end

# frozen_string_literal: true

module Onboarding
  class ProfileFormComponent < ApplicationComponent
    def initialize(profile:)
      @profile = profile
    end

    private

    attr_reader :profile
  end
end

# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class JobPreferencesComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form

      def preferred_regions_value
        Array(form.object.preferred_regions).join(", ")
      end
    end
  end
end

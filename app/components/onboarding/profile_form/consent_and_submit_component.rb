# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class ConsentAndSubmitComponent < ApplicationComponent
      def initialize(form:, profile:)
        @form = form
        @profile = profile
      end

      private

      attr_reader :form, :profile

      def consented?
        profile.consent_given_at.present?
      end
    end
  end
end

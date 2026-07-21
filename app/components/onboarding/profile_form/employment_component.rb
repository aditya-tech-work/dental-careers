# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class EmploymentComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form

      def big_status_options
        CandidateProfile.big_statuses.keys.map { |v| [ v.humanize, v ] }
      end
    end
  end
end

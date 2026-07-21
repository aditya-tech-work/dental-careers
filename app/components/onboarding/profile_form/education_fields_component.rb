# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class EducationFieldsComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form

      def level_options
        Education.levels.keys.map { |v| [ v.upcase, v ] }
      end
    end
  end
end

# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class WorkExperienceFieldsComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form
    end
  end
end

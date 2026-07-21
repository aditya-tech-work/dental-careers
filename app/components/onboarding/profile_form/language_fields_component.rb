# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class LanguageFieldsComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form

      def languages
        Language.order(:name)
      end
    end
  end
end

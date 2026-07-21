# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class LanguagesComponent < ApplicationComponent
      def initialize(form:)
        @form = form
      end

      private

      attr_reader :form
    end
  end
end

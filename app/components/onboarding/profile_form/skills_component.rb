# frozen_string_literal: true

module Onboarding
  module ProfileForm
    class SkillsComponent < ApplicationComponent
      def initialize(profile:)
        @profile = profile
      end

      private

      attr_reader :profile

      def skills
        Skill.order(:function_group, :name)
      end

      def selected?(skill)
        profile.skill_ids.include?(skill.id)
      end
    end
  end
end

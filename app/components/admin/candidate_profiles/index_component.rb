# frozen_string_literal: true

module Admin
  module CandidateProfiles
    class IndexComponent < ApplicationComponent
      def initialize(profiles:)
        @profiles = profiles
      end

      private

      attr_reader :profiles

      def full_name(profile)
        [ profile.first_name, profile.last_name ].compact.join(" ").presence || "Unnamed candidate"
      end

      def job_function(profile)
        profile.desired_job_function&.humanize || "Function not set"
      end

      def location(profile)
        [ profile.city, profile.country ].compact_blank.join(", ").presence || "Location not set"
      end

      def available_from(profile)
        return "Availability not set" if profile.available_from.blank?

        "Available #{profile.available_from.to_fs(:long)}"
      end

      def initials(profile)
        [ profile.first_name, profile.last_name ].compact.map { |part| part.first }.join.upcase.presence || "?"
      end
    end
  end
end

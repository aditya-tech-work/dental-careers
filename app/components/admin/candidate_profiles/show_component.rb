# frozen_string_literal: true

module Admin
  module CandidateProfiles
    class ShowComponent < ApplicationComponent
      def initialize(profile:)
        @profile = profile
      end

      private

      attr_reader :profile

      def full_name
        [ profile.first_name, profile.last_name ].compact.join(" ").presence || "Unnamed candidate"
      end

      def location
        [ profile.city, profile.country ].compact_blank.join(", ").presence || "Location not set"
      end

      def document
        @document ||= profile.candidate_documents.order(created_at: :desc).first
      end

      def cv_available?
        document&.file&.attached?
      end

      def skill_names
        profile.skills.order(:name).pluck(:name)
      end

      def language_labels
        profile.candidate_languages.includes(:language).filter_map do |entry|
          next if entry.language.blank?

          [ entry.language.name, entry.level.presence ].compact.join(" · ")
        end
      end
    end
  end
end

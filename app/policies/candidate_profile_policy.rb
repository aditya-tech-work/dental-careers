# frozen_string_literal: true

class CandidateProfilePolicy < ApplicationPolicy
  def index?
    staff?
  end

  def show?
    staff?
  end

  private

  def staff?
    user&.staff?
  end
end

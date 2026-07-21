class Language < ApplicationRecord
  has_many :candidate_languages, dependent: :destroy
end

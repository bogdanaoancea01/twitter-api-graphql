class Tweet < ApplicationRecord
  validates :uuid, presence: true, uniqueness: true

  has_many :resources, as: :resourceable
end

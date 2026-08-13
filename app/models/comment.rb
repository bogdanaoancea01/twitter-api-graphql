class Comment < ApplicationRecord
  validates :uuid, presence: true, uniqueness: true

  belongs_to :tweet
  has_many :resources, as: :resourceable
end

class Resource < ApplicationRecord
  belongs_to :tweet
  has_many :images
end

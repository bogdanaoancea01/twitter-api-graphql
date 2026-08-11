class Resource < ApplicationRecord
  Resource.inheritance_column = nil
  belongs_to :tweet
  has_many :images
end

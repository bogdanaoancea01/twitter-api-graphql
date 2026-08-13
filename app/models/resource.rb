class Resource < ApplicationRecord
  Resource.inheritance_column = nil
  belongs_to :resourceable, polymorphic: true
  has_many :images
end

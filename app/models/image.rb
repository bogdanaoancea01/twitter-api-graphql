class Image < ApplicationRecord
  Image.inheritance_column = nil
  belongs_to :resource
end

class ChangeImageDimensionsToInteger < ActiveRecord::Migration[8.1]
  def change
    change_column :images, :width, :integer
    change_column :images, :height, :integer
  end
end

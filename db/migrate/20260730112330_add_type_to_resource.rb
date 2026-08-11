class AddTypeToResource < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :type, :string
  end
end

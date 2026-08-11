class CreateImages < ActiveRecord::Migration[8.1]
  def change
    create_table :images do |t|
      t.string :url
      t.string :secure_url
      t.string :type
      t.string :width
      t.string :height
      t.string :alt
      t.belongs_to :resource, null: false, foreign_key: true

      t.timestamps
    end
  end
end

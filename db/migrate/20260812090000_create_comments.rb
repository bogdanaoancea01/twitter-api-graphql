# frozen_string_literal: true

class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.string :uuid, null: false
      t.string :content
      t.references :tweet, null: false, foreign_key: true

      t.timestamps
    end

    add_index :comments, :uuid, unique: true
  end
end

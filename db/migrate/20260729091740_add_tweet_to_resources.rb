class AddTweetToResources < ActiveRecord::Migration[8.1]
  def change
    add_reference :resources, :tweet, null: false, foreign_key: true
  end
end

class AddUuidToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :uuid, :string
  end
end

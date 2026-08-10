class AddConstraintsToTweetsUuid < ActiveRecord::Migration[8.1]
  def change
    change_column_null :tweets, :uuid, false
    add_index :tweets, :uuid, unique: true
  end
end

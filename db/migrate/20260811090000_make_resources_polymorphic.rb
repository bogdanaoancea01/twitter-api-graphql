# frozen_string_literal: true

class MakeResourcesPolymorphic < ActiveRecord::Migration[8.1]
  def up
    add_column :resources, :resourceable_type, :string
    add_column :resources, :resourceable_id, :integer

    execute <<~SQL.squish
      UPDATE resources
         SET resourceable_type = 'Tweet', resourceable_id = tweet_id
       WHERE tweet_id IS NOT NULL
    SQL

    unowned = select_value('SELECT COUNT(*) FROM resources WHERE resourceable_id IS NULL')
    raise "Refusing to migrate: #{unowned} resource(s) would lose their owner" unless unowned.zero?

    change_column_null :resources, :resourceable_type, false
    change_column_null :resources, :resourceable_id, false
    add_index :resources, %i[resourceable_type resourceable_id]

    remove_column :resources, :tweet_id
  end

  def down
    foreign = select_value("SELECT COUNT(*) FROM resources WHERE resourceable_type <> 'Tweet'")

    unless foreign.zero?
      raise ActiveRecord::IrreversibleMigration,
            "#{foreign} resource(s) are not owned by a Tweet and cannot be represented by tweet_id"
    end

    add_column :resources, :tweet_id, :integer
    execute "UPDATE resources SET tweet_id = resourceable_id WHERE resourceable_type = 'Tweet'"
    change_column_null :resources, :tweet_id, false
    add_index :resources, :tweet_id

    remove_column :resources, :resourceable_type
    remove_column :resources, :resourceable_id
  end
end

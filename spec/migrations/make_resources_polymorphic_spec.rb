# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('db/migrate/20260811090000_make_resources_polymorphic')

RSpec.describe MakeResourcesPolymorphic do
  around do |example|
    ActiveRecord::Migration.suppress_messages { example.run }
  end

  after do
    Resource.reset_column_information
  end

  describe 'up' do
    let!(:tweet) do
      Tweet.create!(
        uuid: SecureRandom.uuid,
        content: 'Today I learned https://ogp.me/'
      )
    end

    let!(:resource_id) do
      described_class.new.migrate(:down)
      Resource.reset_column_information

      ActiveRecord::Base.connection.execute(<<~SQL.squish)
        INSERT INTO resources (tweet_id, title, url, created_at, updated_at)
        VALUES (#{tweet.id}, 'Open Graph protocol', 'https://ogp.me/', '2026-08-11', '2026-08-11')
      SQL

      ActiveRecord::Base.connection.select_value('SELECT MAX(id) FROM resources')
    end

    it 'does not lose any resource' do
      expect { described_class.new.migrate(:up) }.not_to change(Resource, :count)
    end

    it 'keeps the resource associated with the same tweet' do
      described_class.new.migrate(:up)
      Resource.reset_column_information

      resource = Resource.find(resource_id)

      expect(resource.resourceable_type).to eq('Tweet')
      expect(resource.resourceable_id).to eq(tweet.id)
    end
  end
end

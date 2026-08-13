# frozen_string_literal: true

class ScrappingJob < ApplicationJob
  queue_as :default

  def perform(record:)
    ScrappingService.new(record).call
  end
end

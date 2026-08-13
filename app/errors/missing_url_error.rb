# frozen_string_literal: true

class MissingUrlError < StandardError
  def initialize
    super('Content must contain at least one URL')
  end
end

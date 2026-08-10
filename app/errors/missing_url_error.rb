# frozen_string_literal: true

class MissingUrlError < StandardError
  def initialize
    super('Tweet content must contain at least one URL')
  end
end

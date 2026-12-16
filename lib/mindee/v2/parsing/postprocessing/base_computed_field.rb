# frozen_string_literal: true

require_relative 'postprocessing_error'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # Base class for all computed fields.
        class BaseComputedField
          # @return [PostprocessingError, nil] Error produced during postprocessing, if any.
          attr_reader :error
        end
      end
    end
  end
end

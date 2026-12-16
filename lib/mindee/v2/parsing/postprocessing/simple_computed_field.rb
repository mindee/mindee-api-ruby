# frozen_string_literal: true

require_relative 'base_computed_field'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # A single primitive computed value.
        class SimpleComputedField < BaseComputedField
          # @return [String, Float, Boolean, nil] Value contained in the field.
          attr_reader :value
        end
      end
    end
  end
end

# frozen_string_literal: true

require_relative 'base_computed_field'
require_relative 'computed_fields'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # A computed field containing a nested set of computed fields.
        class ObjectComputedField < BaseComputedField
          # @return [ComputedFields] Fields contained in the object.
          attr_reader :fields
        end
      end
    end
  end
end

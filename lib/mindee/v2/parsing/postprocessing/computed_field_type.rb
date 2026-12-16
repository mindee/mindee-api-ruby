# frozen_string_literal: true

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # Type of computed field.
        module ComputedFieldType
          # A single primitive computed value.
          SIMPLE = 'SimpleComputedField'
          # A list of computed items.
          LIST = 'ListComputedField'
          # A nested set of computed fields.
          OBJECT = 'ObjectComputedField'
        end
      end
    end
  end
end

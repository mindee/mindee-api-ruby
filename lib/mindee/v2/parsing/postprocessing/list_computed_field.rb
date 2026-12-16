# frozen_string_literal: true

require_relative 'base_computed_field'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # A list of computed items.
        class ListComputedField < BaseComputedField
          # @return [Array<ListComputedField | ObjectComputedField | SimpleComputedField>] Items contained in the list.
          attr_reader :items
        end
      end
    end
  end
end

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

          # @param raw_response [Hash] Raw response hash.
          def initialize(raw_response)
            super(ComputedFieldType::SIMPLE, raw_response)
            value = raw_response['value']
            @value = value.is_a?(Integer) ? value.to_f : value
          end

          # Text following the field's key header in a parent container.
          # @param _indent [Integer]
          # @return [String]
          def to_string(_indent = 0)
            text = to_s
            text.empty? ? '' : " #{text}"
          end

          # Text following a list bullet.
          # @param _indent [Integer]
          # @return [String]
          def to_item_string(_indent = 0)
            to_s
          end

          # @return [String]
          def to_s
            return @value ? 'True' : 'False' if @value.is_a?(TrueClass) || @value.is_a?(FalseClass)

            @value.nil? ? '' : @value.to_s
          end
        end
      end
    end
  end
end

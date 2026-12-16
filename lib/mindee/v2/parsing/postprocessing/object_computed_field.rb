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

          # @param raw_response [Hash] Raw response hash.
          def initialize(raw_response)
            super(ComputedFieldType::OBJECT, raw_response)
            @fields = ComputedFields.new(raw_response['fields'] || {})
          end

          # Get a sub-field by name and ensure it is a SimpleComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [SimpleComputedField]
          # @raise [TypeError] If the field is missing or not a SimpleComputedField.
          def get_simple_field(field_name)
            @fields.get_simple_field(field_name)
          end

          # Get a sub-field by name and ensure it is a ListComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [ListComputedField]
          # @raise [TypeError] If the field is missing or not a ListComputedField.
          def get_list_field(field_name)
            @fields.get_list_field(field_name)
          end

          # Get a sub-field by name and ensure it is an ObjectComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [ObjectComputedField]
          # @raise [TypeError] If the field is missing or not an ObjectComputedField.
          def get_object_field(field_name)
            @fields.get_object_field(field_name)
          end

          # Sub-fields on new lines, indented relative to the parent's indent level.
          # @param indent [Integer]
          # @return [String]
          def to_string(indent = 0)
            return '' if @fields.empty?

            "\n#{@fields.to_string(indent + 1)}"
          end

          # Text following a list bullet.
          # @param indent [Integer]
          # @return [String]
          def to_item_string(indent = 0)
            @fields.to_string(indent + 1).lstrip
          end

          # @return [String]
          def to_s
            to_string
          end
        end
      end
    end
  end
end

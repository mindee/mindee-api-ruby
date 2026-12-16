# frozen_string_literal: true

require_relative 'base_computed_field'
require_relative 'computed_field_type'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # Outputs produced by active postprocessings, keyed by name.
        class ComputedFields < Hash
          # @param raw_response [Hash] Raw computed fields hash.
          def initialize(raw_response)
            super()
            raw_response.each do |key, value|
              self[key.to_s] = BaseComputedField.build(value)
            end
          end

          # Get a field by name and ensure it is a SimpleComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [SimpleComputedField]
          # @raise [TypeError] If the field is missing or not a SimpleComputedField.
          def get_simple_field(field_name)
            # @type var field: untyped
            field = self[field_name]
            unless field&.field_type == ComputedFieldType::SIMPLE
              raise TypeError, "Field #{field_name} is not a SimpleComputedField"
            end

            field
          end

          # Get a field by name and ensure it is a ListComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [ListComputedField]
          # @raise [TypeError] If the field is missing or not a ListComputedField.
          def get_list_field(field_name)
            # @type var field: untyped
            field = self[field_name]
            unless field&.field_type == ComputedFieldType::LIST
              raise TypeError, "Field #{field_name} is not a ListComputedField"
            end

            field
          end

          # Get a field by name and ensure it is an ObjectComputedField.
          # @param field_name [String] Field name to retrieve.
          # @return [ObjectComputedField]
          # @raise [TypeError] If the field is missing or not an ObjectComputedField.
          def get_object_field(field_name)
            # @type var field: untyped
            field = self[field_name]
            unless field&.field_type == ComputedFieldType::OBJECT
              raise TypeError, "Field #{field_name} is not an ObjectComputedField"
            end

            field
          end

          # One line per field, indented by two spaces per level.
          # @param indent [Integer]
          # @return [String]
          def to_string(indent = 0)
            padding = '  ' * indent
            lines = map { |field_name, field| "#{padding}:#{field_name}:#{field.to_string(indent)}" }
            lines.join("\n").gsub(" \n", "\n")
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

# frozen_string_literal: true

require_relative 'computed_field_type'
require_relative 'postprocessing_error'

module Mindee
  module V2
    module Parsing
      module Postprocessing
        # Base class for all computed fields.
        class BaseComputedField
          # @return [String] Type of the field, see {ComputedFieldType}.
          attr_reader :field_type

          # @return [PostprocessingError, nil] Error produced during postprocessing, if any.
          attr_reader :error

          # Builds an instance of the appropriate subclass.
          # @param raw_response [Object] Raw value for the field.
          # @return [SimpleComputedField, ListComputedField, ObjectComputedField]
          def self.build(raw_response)
            if raw_response.is_a?(Array)
              require_relative 'list_computed_field'
              return ListComputedField.new({ 'items' => raw_response })
            end

            unless raw_response.is_a?(Hash)
              require_relative 'simple_computed_field'
              return SimpleComputedField.new({ 'value' => raw_response })
            end

            build_from_hash(raw_response)
          end

          # @param raw_response [Hash] Raw response hash.
          # @return [SimpleComputedField, ListComputedField, ObjectComputedField]
          def self.build_from_hash(raw_response)
            if raw_response.key?('items')
              require_relative 'list_computed_field'
              return ListComputedField.new(raw_response)
            end

            if raw_response.key?('fields')
              require_relative 'object_computed_field'
              return ObjectComputedField.new(raw_response)
            end

            if raw_response.key?('value')
              require_relative 'simple_computed_field'
              return SimpleComputedField.new(raw_response)
            end

            require_relative 'object_computed_field'
            error = raw_response['error']
            fields = raw_response.reject { |key, _| key == 'error' && !error.nil? }
            ObjectComputedField.new({ 'fields' => fields, 'error' => error })
          end
          private_class_method :build_from_hash

          # @param field_type [String] Type of the field.
          # @param raw_response [Hash] Raw response hash.
          def initialize(field_type, raw_response)
            @field_type = field_type
            @error = raw_response['error'].nil? ? nil : PostprocessingError.new(raw_response['error'])
          end
        end
      end
    end
  end
end

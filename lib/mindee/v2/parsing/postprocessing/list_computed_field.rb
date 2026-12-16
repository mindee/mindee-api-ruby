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

          # @param raw_response [Hash] Raw response hash.
          def initialize(raw_response)
            super(ComputedFieldType::LIST, raw_response)
            @items = (raw_response['items'] || []).map { |item| BaseComputedField.build(item) }
          end

          # Return only simple fields.
          # @return [Array<SimpleComputedField>]
          # @raise [TypeError] If an item is not a SimpleComputedField.
          def simple_items
            @items.map do |item|
              # @type var item: untyped
              unless item.field_type == ComputedFieldType::SIMPLE
                raise TypeError, "Invalid field type detected: #{item.class}"
              end

              item
            end
          end

          # Return only object fields.
          # @return [Array<ObjectComputedField>]
          # @raise [TypeError] If an item is not an ObjectComputedField.
          def object_items
            @items.map do |item|
              # @type var item: untyped
              unless item.field_type == ComputedFieldType::OBJECT
                raise TypeError, "Invalid field type detected: #{item.class}"
              end

              item
            end
          end

          # Bullet list, indented relative to the parent's indent level.
          # @param indent [Integer]
          # @return [String]
          def to_string(indent = 0)
            padding = '  ' * (indent + 1)
            @items.map { |item| "\n#{padding}* #{item.to_item_string(indent + 1)}" }.join
          end

          # Text following a list bullet.
          # @param indent [Integer]
          # @return [String]
          def to_item_string(indent = 0)
            to_string(indent)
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

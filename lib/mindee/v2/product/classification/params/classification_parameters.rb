# frozen_string_literal: true

module Mindee
  module V2
    module Product
      module Classification
        # Classification parameters.
        module Params
          # Parameters accepted by the classification utility v2 endpoint.
          class ClassificationParameters < Mindee::V2::ClientOptions::BaseClassifierProductParameters
            # @return [String] Slug for the endpoint.
            def self.slug
              'classification'
            end

            # @param [String] model_id ID of the model
            # @param [String, nil] file_alias File alias, if applicable.
            # @param [Array<String>, nil] webhook_ids List of webhook IDs to propagate the API response to.
            # @param [Boolean, nil] close_file Whether to close the file after parsing.
            # @param [String, nil] extraction_text_context Pass additional context to the extraction model chained
            #   to this utility inference.
            def initialize(
              model_id,
              file_alias: nil,
              webhook_ids: nil,
              close_file: true,
              extraction_text_context: nil
            )
              super
            end

            # Loads the parameters from a Hash.
            # @param [Hash] params Parameters to provide as a hash.
            # @return [ClassificationParameters]
            def self.from_hash(params: {})
              ClassificationParameters.new(
                params.fetch(:model_id),
                file_alias: params.fetch(:file_alias, nil),
                webhook_ids: params.fetch(:webhook_ids, nil),
                close_file: params.fetch(:close_file, true),
                extraction_text_context: params.fetch(:extraction_text_context, nil)
              )
            end
          end
        end
      end
    end
  end
end

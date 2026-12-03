# frozen_string_literal: true

module Mindee
  module V2
    module ClientOptions
      # Base parameters for classification-based products.
      class BaseClassifierProductParameters < BaseProductParameters
        # @return [String, nil] Pass additional context to the extraction model chained to this utility inference.
        attr_reader :extraction_text_context

        # @param [String] model_id ID of the model
        # @param [String, nil] file_alias File alias, if applicable.
        # @param [Array<String>, nil] webhook_ids List of webhook IDs to propagate the API response to.
        # @param [Boolean, nil] close_file Whether to close the file after parsing.
        # @param [String, nil] extraction_text_context Pass additional context to the extraction model
        #   chained to this utility inference.
        def initialize(
          model_id,
          file_alias: nil,
          webhook_ids: nil,
          close_file: true,
          extraction_text_context: nil
        )
          super(
            model_id,
            file_alias: file_alias,
            webhook_ids: webhook_ids,
            close_file: close_file
          )

          if !extraction_text_context.nil? && !extraction_text_context.is_a?(String)
            raise Error::MindeeInputError, 'Extraction text context must be a string.'
          end

          @extraction_text_context = extraction_text_context
        end

        # Load from a hash
        # @param [Hash] params Parameters to provide as a hash.
        # @return [BaseClassifierProductParameters]
        def self.from_hash(params: {})
          cleaned_params = load_from_hash(params: params)
          new(
            cleaned_params[:model_id],
            file_alias: cleaned_params[:file_alias],
            webhook_ids: cleaned_params[:webhook_ids],
            close_file: cleaned_params[:close_file],
            extraction_text_context: cleaned_params[:extraction_text_context]
          )
        end

        # Loads parameters from a Hash.
        # @param [Hash] params Parameters to provide as a hash.
        # @return [Hash]
        def self.load_from_hash(params: {})
          cleaned_params = super
          cleaned_params[:extraction_text_context] =
            params[:extraction_text_context] || params['extraction_text_context']
          cleaned_params
        end

        # Gets the request parameters for the endpoint.
        # @return [Hash{String => String, Array<String>}]
        def request_parameters
          params = super
          text_context = @extraction_text_context
          params['extraction_text_context'] = text_context if text_context
          params
        end
      end
    end
  end
end

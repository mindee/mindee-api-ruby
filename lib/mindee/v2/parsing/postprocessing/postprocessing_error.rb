# frozen_string_literal: true

module Mindee
  module V2
    module Parsing
      # Postprocessing submodule for V2.
      module Postprocessing
        # Error produced during postprocessing execution.
        class PostprocessingError
          # @return [String] A machine-readable code specific to the occurrence of the problem.
          attr_reader :code

          # @return [String] A human-readable explanation specific to the occurrence of the problem.
          attr_reader :detail

          # @return [String] A short, human-readable summary of the problem.
          attr_reader :title

          # @param raw_response [Hash] Raw error hash.
          def initialize(raw_response)
            @code = raw_response['code']
            @detail = raw_response['detail']
            @title = raw_response['title']
          end
        end
      end
    end
  end
end

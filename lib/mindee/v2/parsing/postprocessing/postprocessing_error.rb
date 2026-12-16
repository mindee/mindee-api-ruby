# frozen_string_literal: true

module Mindee
  module V2
    module Parsing
      # Postprocessing submodule for V2.
      module Postprocessing
        # Error produced during postprocessing execution.
        class PostprocessingError
          # @return [String] Postprocessing error code.
          attr_reader :code

          # @return [String] Postprocessing error message.
          attr_reader :message

          # @param raw_response [Hash] Raw error hash.
          def initialize(raw_response)
            @code = raw_response['code']
            @message = raw_response['message']
          end
        end
      end
    end
  end
end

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
        end
      end
    end
  end
end

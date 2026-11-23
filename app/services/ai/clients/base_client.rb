module Ai
  module Clients
    class BaseClient
      def generate(system:, message:, images:, output_schema:, max_tokens: 2048)
        raise NotImplementedError
      end
    end
  end
end
module Ai
  module Orchestration
    class OutfitRecommendation
      def initialize(
        context_builder: Context::WardrobeBuilder.new,
        prompt: Prompts::OutfitRecommendation.new,
        client: nil,
        parser: ResponseParsers::OutfitRecommendation.new
      )
        @context_builder = context_builder
        @prompt = prompt
        @client = ai_client
        @parser = parser
      end

      def call(user:, request:)
        request = request.to_h.symbolize_keys

        context = context_builder.call(
          user: user,
          excluded_item_ids: request[:excluded_item_ids] || []
        )

        message = prompt.message(
          context: context,
          request: request.except(:excluded_item_ids)
        )

        attempts = 0

        begin
          attempts += 1

          response = ai_client.generate(
            system: prompt.system,
            message: message,
            images: context[:images],
            output_schema: prompt.output_schema
          )

          parser.call(
            response,
            wardrobe_items: context[:wardrobe_items]
          )
        rescue ResponseParsers::OutfitRecommendation::InvalidResponse => e
          raise if attempts >= MAX_ATTEMPTS

          message = <<~MESSAGE
            Your previous recommendation was rejected.

            Validation error:
            #{e.message}

            Please generate a corrected recommendation.
            Follow all wardrobe category and item ID restrictions.
            Return valid JSON matching the required schema.
          MESSAGE

          retry
        end
      end

      private

      attr_reader :context_builder, :prompt, :client, :parser

      def ai_client
        @client ||= ClientFactory.build
      end
    end
  end
end
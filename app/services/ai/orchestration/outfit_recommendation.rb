module Ai
  module Orchestration
    class OutfitRecommendation
      def initialize(
        context_builder: Context::WardrobeBuilder.new,
        location_builder: Context::LocationBuilder.new,
        weather_builder: Context::WeatherBuilder.new,
        prompt: Prompts::OutfitRecommendation.new,
        client: nil,
        parser: ResponseParsers::OutfitRecommendation.new
      )
        @context_builder = context_builder
        @location_builder = location_builder
        @weather_builder = weather_builder
        @prompt = prompt
        @client = client || ClientFactory.build
        @parser = parser
      end

      def call(user:, request:)
        request = request.to_h.symbolize_keys

        wardrobe_context = context_builder.call(
          user: user,
          excluded_item_ids: request[:excluded_item_ids] || []
        )

        location = location_builder.call(
          user: user,
          request_location: request[:location]
        )

        planned_for = parse_planned_for(request[:planned_for])

        weather = weather_builder.call(
          location: location,
          planned_for: planned_for
        )

        context = wardrobe_context.merge(
          location: location,
          weather: weather
        )

        message = prompt.message(
          context: context,
          request: request.except(:excluded_item_ids, :location)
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
            Follow all wardrobe category, item ID and fragrance restrictions.
            Return valid JSON matching the required schema.
          MESSAGE

          retry
        end
      end

      private

      def parse_planned_for(value)
        return if value.blank?

        time = Time.iso8601(value.to_s)

        raise ArgumentError, "planned_for cannot be in the past" if time < Time.current

        time
      rescue ArgumentError
        raise ArgumentError, "planned_for must be a valid future ISO 8601 timestamp"
      end

      attr_reader :context_builder, :location_builder,
                  :weather_builder, :prompt, :client, :parser

      def ai_client
        @client ||= ClientFactory.build
      end
    end
  end
end
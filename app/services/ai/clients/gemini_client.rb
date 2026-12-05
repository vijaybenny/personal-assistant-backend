require "base64"
require "json"
require "net/http"
require "uri"

module Ai
  module Clients  
    class GeminiClient < BaseClient
      API_URL = "https://generativelanguage.googleapis.com/v1beta/models".freeze

      class Error < StandardError; end
      class ConfigurationError < Error; end

      class APIError < Error
        attr_reader :http_status, :provider_code, :provider_status

        def initialize(message, http_status:, provider_code: nil, provider_status: nil)
          super(message)

          @http_status = http_status
          @provider_code = provider_code
          @provider_status = provider_status
        end
      end

      def initialize(
        api_key: Rails.configuration.x.gemini.api_key,
        model: Rails.configuration.x.gemini.model
      )
        raise ConfigurationError, "Gemini API key is missing" if api_key.blank?
        raise ConfigurationError, "Gemini model is missing" if model.blank?

        @api_key = api_key
        @model = model
      end

      def generate(system:, message:, images: [], output_schema:, max_tokens: 2048)
        uri = URI("#{API_URL}/#{model}:generateContent")

        request = Net::HTTP::Post.new(uri)
        request["Content-Type"] = "application/json"
        request["x-goog-api-key"] = api_key

        request.body = JSON.generate(
          systemInstruction: {
            parts: [{ text: system }]
          },
          contents: [
            {
              role: "user",
              parts: build_parts(message, images)
            }
          ],
          generationConfig: {
            responseMimeType: "application/json",
            responseSchema: normalize_schema(output_schema),
            maxOutputTokens: max_tokens
          }
        )

        # Rails.logger.debug(
        #   "Gemini request structure: #{request.body.inspect}"
        # )

        # Rails.logger.debug(
        #   "Gemini parts structure: #{request.body.dig(:contents, 0, :parts).map { |part|
        #     part.transform_values { |value|
        #       value.is_a?(Hash) ? value.keys : value.class.name
        #     }
        #   }.inspect}"
        # )

        response = Net::HTTP.start(
          uri.hostname,
          uri.port,
          use_ssl: true,
          open_timeout: 5,
          read_timeout: 60
        ) do |http|
          http.request(request)
        end

        parse_response(response)
      rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError => e
        raise APIError, "Gemini request failed: #{e.class}"
      end

      def test_connection
        response = generate(
          system: "You are a helpful assistant. Respond briefly.",
          message: 'Return a JSON object with message set to "Gemini connection successful."',
          output_schema: {
            type: "OBJECT",
            properties: {
              message: { type: "STRING" }
            },
            required: ["message"]
          },
          images: [],
          max_tokens: 100
        )

        result = JSON.parse(response[:text])
        
        {
          success: true,
          message: result.fetch("message"),
          model: response[:model],
          usage: response[:usage]
        }
      rescue Error => e
        {
          success: false,
          error: e.message
        }
      rescue JSON::ParserError, KeyError => e
        {
          success: false,
          error: "Unexpected response: #{e.message}"
        }
      end

      private

      attr_reader :api_key, :model

      def build_parts(message, images)
        parts = [
          { text: message.to_s }
        ]

        images.each do |image|
          parts << {
            text: "This is the photograph of wardrobe item ID #{image[:item_id]}."
          }

          parts << {
            inlineData: {
              mimeType: image[:mime_type],
              data: Base64.strict_encode64(image[:data])
            }
          }
        end

        parts
      end

      def parse_response(response)
        body = JSON.parse(response.body)
        
        unless response.is_a?(Net::HTTPSuccess)
          error = body.dig("error") || {}

          raise APIError.new(
            error["message"] || "AI provider request failed",
            http_status: response.status,
            provider_code: error["code"],
            provider_status: error["status"]
          )
        end

        candidate = body.fetch("candidates", []).first
        raise APIError, "Gemini returned no candidates" unless candidate

        text = candidate.dig("content", "parts")&.filter_map do |part|
          part["text"]
        end&.join

        raise APIError, "Gemini returned no text content" if text.blank?

        {
          text: text,
          model: body["modelVersion"] || model,
          usage: body["usageMetadata"],
          finish_reason: candidate["finishReason"]
        }
      rescue JSON::ParserError
        raise APIError.new(
          "Gemini returned an invalid JSON response",
          status: response.code.to_i
        )
      end

      def normalize_schema(schema)
        case schema
        when Hash
          schema.each_with_object({}) do |(key, value), result|
            next if key.to_s == "additionalProperties"

            result[key] = normalize_schema(value)
          end
        when Array
          schema.map { |value| normalize_schema(value) }
        else
          schema
        end
      end
    end
  end
end

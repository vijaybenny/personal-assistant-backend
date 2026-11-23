require "net/http"
require "json"
require "uri"

module Ai
  module Clients
    class AnthropicClient < BaseClient
      API_URL = "https://api.llmsrelay.com/v1/messages"
      API_VERSION = "2023-06-01"

      class Error < StandardError; end
      class ConfigurationError < Error; end

      class APIError < Error
        attr_reader :status

        def initialize(message, status: nil)
          @status = status
          super(message)
        end
      end

      def initialize(
        api_key: Rails.configuration.x.anthropic.api_key,
        model: Rails.configuration.x.anthropic.model
      )
        raise ConfigurationError, "Anthropic API key is missing" if api_key.blank?
        raise ConfigurationError, "Anthropic model is missing" if model.blank?

        @api_key = api_key
        @model = model
      end

      def generate(system:, message:, output_schema:, max_tokens: 2048)
        uri = URI(API_URL)

        request = Net::HTTP::Post.new(uri)
        request["Content-Type"] = "application/json"
        request["x-api-key"] = api_key
        request["anthropic-version"] = API_VERSION

        request.body = JSON.generate(
          model: model,
          max_tokens: max_tokens,
          system: system,
          messages: [
            { role: "user", content: message }
          ],
          output_config: {
            format: {
              type: "json_schema",
              schema: output_schema
            }
          }
        )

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
      rescue Net::OpenTimeout, Net::ReadTimeout, SocketError => e
        raise APIError, "Anthropic request failed: #{e.class}"
      end

      def test_connection
        response = generate(
          system: "You are a helpful assistant. Respond briefly.",
          message: "Reply with exactly: Anthropic connection successful.",
          max_tokens: 100,
          output_schema: {
            type: "object",
            properties: {
              message: { type: "string" }
            },
            required: ["message"],
            additionalProperties: false
          }
        )

        {
          success: true,
          message: response[:text],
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

      def parse_response(response)
        body = JSON.parse(response.body)

        unless response.is_a?(Net::HTTPSuccess)
          message = body.dig("error", "message") || "Anthropic API request failed"

          raise APIError.new(message, status: response.code.to_i)
        end

        text_block = body.fetch("content", []).find do |block|
          block["type"] == "text"
        end

        raise APIError, "Anthropic returned no text content" unless text_block

        {
          text: text_block.fetch("text"),
          model: body["model"],
          usage: body["usage"],
          stop_reason: body["stop_reason"]
        }
      rescue JSON::ParserError
        raise APIError.new(
          "Anthropic returned an invalid JSON response",
          status: response.code.to_i
        )
      end
    end
  end
end

module Ai
  class ClientFactory
    PROVIDERS = {
      "gemini" => Clients::GeminiClient,
      "anthropic" => Clients::AnthropicClient
    }.freeze

    def self.build(provider: nil)
      provider ||= Rails.configuration.x.ai.provider

      client_class = PROVIDERS[provider.to_s.downcase]

      raise ArgumentError, "Unsupported AI provider: #{provider}" unless client_class

      client_class.new
    end
  end
end
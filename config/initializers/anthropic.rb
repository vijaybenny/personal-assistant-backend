Rails.application.config.x.anthropic.api_key =
  Rails.application.credentials.dig(:anthropic, :api_key).presence ||
  ENV["ANTHROPIC_API_KEY"]

Rails.application.config.x.anthropic.model =
  ENV["ANTHROPIC_MODEL"]
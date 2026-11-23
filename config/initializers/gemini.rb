Rails.application.config.x.gemini.api_key =
  ENV["GEMINI_API_KEY"]

Rails.application.config.x.gemini.model =
  ENV.fetch("GEMINI_MODEL", "gemini-3.8-flash")
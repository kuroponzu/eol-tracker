Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
    ENV["GOOGLE_CLIENT_ID"],
    ENV["GOOGLE_CLIENT_SECRET"],
    scope: "email,profile",
    prompt: "select_account",
    skip_jwt: true
end

OmniAuth.config.allowed_request_methods = [ :post ]
OmniAuth.config.silence_get_warning = true

OmniAuth.config.on_failure = ->(env) {
  message = env["omniauth.error"]&.message || env["omniauth.error.type"]
  Rails.logger.warn "[OmniAuth] failure: #{message}"
  [ 302, { "Location" => "/?auth_error=#{ERB::Util.url_encode(message.to_s)}" }, [] ]
}

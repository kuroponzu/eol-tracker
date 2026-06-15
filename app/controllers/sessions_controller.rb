class SessionsController < ApplicationController
  skip_before_action :require_login!, only: [ :create, :failure ]

  def create
    auth = request.env["omniauth.auth"]
    user = User.from_google_omniauth(auth)
    bootstrap_team(user)
    session[:user_id] = user.id
    redirect_to root_path, notice: "ログインしました"
  rescue => e
    Rails.logger.error("[Sessions#create] #{e.class}: #{e.message}")
    redirect_to welcome_path, alert: "ログインに失敗しました"
  end

  def destroy
    reset_session
    redirect_to welcome_path, notice: "ログアウトしました"
  end

  def failure
    redirect_to welcome_path, alert: "認証に失敗しました: #{params[:message]}"
  end

  private

  def bootstrap_team(user)
    return if user.teams.any?
    team = Team.create!(name: "#{user.name.presence || user.email.split('@').first} のチーム")
    Membership.create!(team: team, user: user, role: "admin")
  end
end

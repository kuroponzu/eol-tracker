class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  helper_method :current_user, :current_team, :signed_in?

  before_action :require_login!

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def signed_in?
    current_user.present?
  end

  def require_login!
    return if signed_in?
    redirect_to welcome_path
  end

  def current_team
    return nil unless current_user
    @current_team ||= begin
      preferred = current_user.teams.find_by(id: session[:team_id])
      preferred || current_user.teams.first
    end
  end

  def require_current_team!
    return if current_team
    redirect_to new_team_path, alert: "チームを作成してください"
  end
end

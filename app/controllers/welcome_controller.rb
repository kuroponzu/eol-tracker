class WelcomeController < ApplicationController
  skip_before_action :require_login!

  def index
    redirect_to root_path and return if signed_in?
  end
end

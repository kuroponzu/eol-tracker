class TeamsController < ApplicationController
  def index
    @teams = current_user.teams.order(:name)
  end

  def new
    @team = Team.new
  end

  def create
    @team = Team.new(team_params)
    if @team.save
      Membership.create!(team: @team, user: current_user, role: "admin")
      session[:team_id] = @team.id
      redirect_to root_path, notice: "チームを作成しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @team = current_user.teams.find(params[:id])
    @memberships = @team.memberships.includes(:user)
  end

  def update
    @team = current_user.teams.find(params[:id])
    authorize_admin!(@team)
    if @team.update(team_params)
      redirect_to team_path(@team), notice: "更新しました"
    else
      render :show, status: :unprocessable_entity
    end
  end

  def switch
    team = current_user.teams.find(params[:id])
    session[:team_id] = team.id
    redirect_to root_path, notice: "#{team.name} に切り替えました"
  end

  private

  def team_params
    params.require(:team).permit(:name)
  end

  def authorize_admin!(team)
    membership = team.memberships.find_by(user: current_user)
    return if membership&.admin?
    redirect_to team_path(team), alert: "管理者権限が必要です"
  end
end

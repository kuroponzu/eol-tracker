class MembershipsController < ApplicationController
  before_action :load_team

  def create
    authorize_admin!
    user = User.find_by(email: params[:email])
    if user.nil?
      redirect_to team_path(@team), alert: "そのメールアドレスのユーザーは未登録です（先に Google ログインしてもらってください）" and return
    end
    @team.memberships.find_or_create_by!(user: user) { _1.role = params[:role].presence || "member" }
    redirect_to team_path(@team), notice: "メンバーを追加しました"
  end

  def destroy
    authorize_admin!
    membership = @team.memberships.find(params[:id])
    if membership.user_id == current_user.id
      redirect_to team_path(@team), alert: "自分自身を削除できません" and return
    end
    membership.destroy!
    redirect_to team_path(@team), notice: "メンバーを削除しました"
  end

  private

  def load_team
    @team = current_user.teams.find(params[:team_id])
  end

  def authorize_admin!
    membership = @team.memberships.find_by(user: current_user)
    return if membership&.admin?
    redirect_to team_path(@team), alert: "管理者権限が必要です"
  end
end

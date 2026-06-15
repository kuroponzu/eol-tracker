class NotificationRulesController < ApplicationController
  before_action :require_current_team!

  def show
    @rule = current_team.notification_rule || current_team.create_notification_rule!
  end

  def update
    @rule = current_team.notification_rule || current_team.create_notification_rule!
    @rule.thresholds = parse_csv(params.dig(:notification_rule, :thresholds))
    @rule.recipients = parse_csv(params.dig(:notification_rule, :recipients))
    if @rule.save
      redirect_to notification_rule_path, notice: "通知設定を更新しました"
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def parse_csv(value)
    value.to_s.split(/[,\s]+/).reject(&:blank?)
  end
end

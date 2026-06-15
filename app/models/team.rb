class Team < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :subscriptions, dependent: :destroy
  has_one :notification_rule, dependent: :destroy

  validates :name, presence: true

  after_create :ensure_notification_rule

  private

  def ensure_notification_rule
    create_notification_rule! if notification_rule.nil?
  end
end

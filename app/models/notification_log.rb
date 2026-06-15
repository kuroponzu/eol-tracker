class NotificationLog < ApplicationRecord
  belongs_to :subscription

  validates :threshold_days, presence: true,
    uniqueness: { scope: :subscription_id }
  validates :sent_at, presence: true
end

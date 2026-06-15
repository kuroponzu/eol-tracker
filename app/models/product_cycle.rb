class ProductCycle < ApplicationRecord
  belongs_to :product
  has_many :subscriptions, dependent: :destroy

  validates :cycle, presence: true, uniqueness: { scope: :product_id }

  scope :upcoming_eol, ->(within_days = 90) {
    where(eol_date: Date.current..(Date.current + within_days.days))
  }

  def days_until_eol
    return nil if eol_date.nil?
    (eol_date - Date.current).to_i
  end

  def eol_status
    return :unknown if eol_date.nil? && !already_eol
    return :expired if already_eol || (eol_date && eol_date < Date.current)
    days = days_until_eol
    return :critical if days <= 30
    return :warning if days <= 90
    :ok
  end
end

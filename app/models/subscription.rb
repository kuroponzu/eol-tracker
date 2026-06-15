class Subscription < ApplicationRecord
  belongs_to :team
  belongs_to :product
  belongs_to :product_cycle
  has_many :notification_logs, dependent: :destroy

  validates :product_cycle_id, uniqueness: { scope: :team_id }
  validate :product_cycle_belongs_to_product

  scope :ordered_by_eol, -> {
    joins(:product_cycle).order(Arel.sql("product_cycles.eol_date IS NULL, product_cycles.eol_date ASC"))
  }

  private

  def product_cycle_belongs_to_product
    return if product_cycle&.product_id == product_id
    errors.add(:product_cycle, "must belong to the same product")
  end
end

class Product < ApplicationRecord
  has_many :product_cycles, dependent: :destroy
  has_many :subscriptions, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
  validates :name, presence: true

  scope :search, ->(q) {
    next all if q.blank?
    where("slug LIKE :q OR name LIKE :q", q: "%#{q.downcase}%")
  }
end

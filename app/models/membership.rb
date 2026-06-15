class Membership < ApplicationRecord
  ROLES = %w[admin member].freeze

  belongs_to :team
  belongs_to :user

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :team_id }

  def admin? = role == "admin"
end

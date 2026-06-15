class User < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :teams, through: :memberships

  validates :email, presence: true, uniqueness: true
  validates :google_uid, presence: true, uniqueness: true

  def self.from_google_omniauth(auth)
    user = find_or_initialize_by(google_uid: auth["uid"])
    user.email = auth.dig("info", "email")
    user.name = auth.dig("info", "name")
    user.avatar_url = auth.dig("info", "image")
    user.save!
    user
  end
end

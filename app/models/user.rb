# frozen_string_literal: true

class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable, :validatable,
    :jwt_authenticatable, jwt_revocation_strategy: self

  self.skip_session_storage = [:http_auth, :params_auth]

  enum :role, {
    user: "user",
    admin: "admin"
  }

  has_many :posts, dependent: :destroy
  has_many :comments

  validates :first_name, :last_name, :bio, presence: true
  validates :username, presence: true, uniqueness: true

  def jwt_payload
    super.merge(
      "email": email,
      "first_name": first_name,
      "last_name": last_name,
      "username": username,
      "bio": bio
    )
  end
end

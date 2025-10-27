class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_many :reviews, dependent: :destroy

  # Validations
  validates :full_name, presence: true, length: { maximum: 255 }

  # Scopes
  scope :banned, -> { where(banned: true) }
  scope :not_banned, -> { where(banned: false) }

  # Instance methods
  def banned?
    banned
  end
end

class User < ApplicationRecord
  attr_writer :login

  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable,
         authentication_keys: [:login]

  has_one :pitch, dependent: :nullify
  has_many :notifications

  before_validation :normalise_username_and_email

  validates :full_name, presence: true, unless: :admin?

  validates :username,
            uniqueness: { case_sensitive: false },
            length: { minimum: 3, maximum: 30 },
            format: {
              with: /\A[a-zA-Z0-9_.]+\z/,
              message: "can only contain letters, numbers, underscores and full stops"
            },
            allow_blank: true

  validates :email,
            uniqueness: { case_sensitive: false },
            allow_blank: true

  validate :email_or_username_present

  def login
    @login || username || email
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login).to_s.strip.downcase

    return nil if login.blank?

    where(conditions)
      .where(
        "LOWER(email) = :login OR LOWER(username) = :login",
        login: login
      )
      .first
  end

  # Prevent Devise Validatable from requiring an email.
  def email_required?
    false
  end

  def email_changed?
    email.present? && super
  end

  private

  def email_or_username_present
    return if email.present? || username.present?

    errors.add(:base, "An email address or username is required")
  end

  def normalise_username_and_email
    self.email = email.to_s.strip.downcase.presence
    self.username = username.to_s.strip.downcase.presence
  end
end
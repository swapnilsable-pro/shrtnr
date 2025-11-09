require "securerandom"
require "uri"

class ShortUrl < ApplicationRecord
  SHORT_CODE_LENGTH = 8
  MAX_SHORT_CODE_ATTEMPTS = 10

  has_many :click_events, dependent: :destroy

  scope :active, -> { where(active: true) }

  validates :original_url, presence: true
  validates :short_code, presence: true, uniqueness: { case_sensitive: false }
  validate :original_url_must_be_http
  validate :prevent_duplicate_active_original_url, if: :active?

  before_validation :normalize_original_url
  before_validation :assign_short_code, on: :create

  def deactivate
    return true unless active?

    self.active = false
    self.deactivated_at = Time.current
    save
  end

  def track_click!(timestamp: Time.current)
    click_events.create!(clicked_at: timestamp)
  end

  private

  def normalize_original_url
    self.original_url = original_url&.strip
  end

  def assign_short_code
    return if short_code.present?

    self.short_code = self.class.generate_unique_short_code
  end

  def self.generate_unique_short_code
    MAX_SHORT_CODE_ATTEMPTS.times do
      candidate = SecureRandom.alphanumeric(SHORT_CODE_LENGTH).downcase
      next if exists?(short_code: candidate)

      return candidate
    end

    raise StandardError, "Unable to generate unique short code"
  end

  def original_url_must_be_http
    return if original_url.blank?

    uri = URI.parse(original_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    errors.add(:original_url, "must be a valid HTTP/HTTPS URL")
  else
    errors.add(:original_url, "must be a valid HTTP/HTTPS URL")
  end

  def prevent_duplicate_active_original_url
    return if original_url.blank?

    scope = ShortUrl.active.where(original_url: original_url)
    scope = scope.where.not(id: id) if persisted?
    errors.add(:original_url, "already has an active short URL") if scope.exists?
  end
end

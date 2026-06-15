class NotificationRule < ApplicationRecord
  DEFAULT_THRESHOLDS = [ 60, 30, 14, 7 ].freeze

  belongs_to :team

  validate :validate_thresholds_format
  validate :validate_recipients_format

  def thresholds
    parse_json(thresholds_days, DEFAULT_THRESHOLDS).map(&:to_i).uniq.sort.reverse
  end

  def thresholds=(array)
    self.thresholds_days = JSON.dump(Array(array).map(&:to_i))
  end

  def recipients
    parse_json(recipient_emails, [])
  end

  def recipients=(array)
    self.recipient_emails = JSON.dump(Array(array).map(&:to_s).reject(&:blank?))
  end

  def effective_recipients
    explicit = recipients
    return explicit if explicit.any?
    team.users.pluck(:email).compact.uniq
  end

  private

  def parse_json(raw, default)
    return default if raw.blank?
    parsed = JSON.parse(raw)
    parsed.is_a?(Array) ? parsed : default
  rescue JSON::ParserError
    default
  end

  def validate_thresholds_format
    JSON.parse(thresholds_days).then do |v|
      errors.add(:thresholds_days, "must be an array of integers") unless v.is_a?(Array) && v.all? { _1.is_a?(Integer) || _1.to_s.match?(/\A\d+\z/) }
    end
  rescue JSON::ParserError
    errors.add(:thresholds_days, "must be valid JSON")
  end

  def validate_recipients_format
    JSON.parse(recipient_emails).then do |v|
      errors.add(:recipient_emails, "must be an array of strings") unless v.is_a?(Array) && v.all? { _1.is_a?(String) }
    end
  rescue JSON::ParserError
    errors.add(:recipient_emails, "must be valid JSON")
  end
end

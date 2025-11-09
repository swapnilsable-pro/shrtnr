module TimeZoneHelper
  ISO_OFFSET_REGEX = /\A([+-])(\d{1,2})(?::?(\d{2}))?\z/.freeze

  module_function

  def resolve_time_zone(value)
    return default_time_zone if value.blank?

    zone = ActiveSupport::TimeZone[value] || offset_zone(value)
    return zone if zone

    raise ArgumentError, "Invalid timezone"
  end

  def offset_zone(raw_value)
    normalized = raw_value.to_s.strip
    return default_time_zone if normalized.casecmp("Z").zero?

    match = ISO_OFFSET_REGEX.match(normalized)
    return unless match

    hours = match[2].to_i
    minutes = (match[3].presence || "00").to_i
    total_minutes = hours * 60 + minutes
    total_minutes *= -1 if match[1] == "-"
    total_seconds = total_minutes * 60

    ActiveSupport::TimeZone.all.find { |tz| tz.utc_offset == total_seconds } ||
      ActiveSupport::TimeZone.new(formatted_offset_name(total_seconds), total_seconds)
  end

  def formatted_offset_name(total_seconds)
    sign = total_seconds.negative? ? "-" : "+"
    absolute = total_seconds.abs
    hours = absolute / 3600
    minutes = (absolute % 3600) / 60
    "UTC#{format('%s%02d:%02d', sign, hours, minutes)}"
  end

  def default_time_zone
    Time.zone || ActiveSupport::TimeZone["UTC"]
  end
end

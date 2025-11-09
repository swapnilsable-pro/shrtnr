class ShortUrlAnalyticsSerializer
  def initialize(analytics_entry, base_url:)
    @analytics_entry = analytics_entry
    @base_url = base_url
  end

  def as_json(*)
    {
      short_url: ShortUrlSerializer.new(short_url, base_url: base_url).as_json,
      metrics: {
        total_click_count: analytics_entry.total_clicks,
        filtered_click_count: analytics_entry.filtered_clicks
      }
    }
  end

  private

  attr_reader :analytics_entry, :base_url

  def short_url
    analytics_entry.short_url
  end
end

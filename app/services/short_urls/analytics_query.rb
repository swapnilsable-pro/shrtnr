module ShortUrls
  class AnalyticsQuery
    AnalyticsEntry = Struct.new(:short_url, :total_clicks, :filtered_clicks, keyword_init: true)

    def self.call(start_time:, end_time:)
      new(start_time: start_time, end_time: end_time).call
    end

    def initialize(start_time:, end_time:)
      @start_time = start_time
      @end_time = end_time
    end

    def call
      short_urls = ShortUrl.order(created_at: :desc)
      return [] if short_urls.empty?

      ids = short_urls.pluck(:id)
      total_counts = grouped_counts(ids)
      filtered_counts = range_requested? ? grouped_counts(ids, start_time: start_time, end_time: end_time) : total_counts

      short_urls.map do |short_url|
        AnalyticsEntry.new(
          short_url: short_url,
          total_clicks: total_counts.fetch(short_url.id, 0),
          filtered_clicks: filtered_counts.fetch(short_url.id, 0)
        )
      end
    end

    private

    attr_reader :start_time, :end_time

    def grouped_counts(ids, start_time: nil, end_time: nil)
      return Hash.new(0) if ids.empty?

      scope = ClickEvent.where(short_url_id: ids)
      scope = scope.where(ClickEvent.arel_table[:clicked_at].gteq(start_time)) if start_time
      scope = scope.where(ClickEvent.arel_table[:clicked_at].lteq(end_time)) if end_time
      scope.group(:short_url_id).count
    end

    def range_requested?
      start_time.present? || end_time.present?
    end
  end
end

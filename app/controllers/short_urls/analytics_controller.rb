module ShortUrls
  class AnalyticsController < ApplicationController
    include TimeZoneHelper

    def index
      time_zone = fetch_time_zone(params[:timezone])
      start_time = normalize_boundary(params[:start_date], time_zone)
      end_time = normalize_boundary(params[:end_date], time_zone)

      if start_time && end_time && end_time < start_time
        raise ActionController::BadRequest, "`end_date` must be after `start_date`"
      end

      results = ShortUrls::AnalyticsQuery.call(
        start_time: start_time&.utc,
        end_time: end_time&.utc
      )

      render json: { data: serialize_results(results) }
    rescue ActionController::BadRequest => e
      render json: { errors: { analytics: [e.message] } }, status: :unprocessable_entity
    end

    private

    def fetch_time_zone(value)
      resolve_time_zone(value)
    rescue ArgumentError => e
      raise ActionController::BadRequest, e.message
    end

    def normalize_boundary(value, zone)
      return if value.blank?

      zone.parse(value.to_s)
    rescue ArgumentError
      raise ActionController::BadRequest, "Invalid date format"
    end

    def serialize_results(results)
      results.map do |entry|
        ShortUrlAnalyticsSerializer.new(entry, base_url: request.base_url).as_json
      end
    end
  end
end

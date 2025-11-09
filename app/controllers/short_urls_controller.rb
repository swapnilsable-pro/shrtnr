class ShortUrlsController < ApplicationController
  def create
    short_url = ShortUrl.new(short_url_params)

    if short_url.save
      render json: { data: serialize_short_url(short_url) }, status: :created
    else
      render json: { errors: short_url.errors.to_hash(true) }, status: :unprocessable_entity
    end
  end

  def batch
    urls = normalized_batch_urls

    if urls.empty?
      render json: { errors: { urls: ["must include at least one URL"] } }, status: :unprocessable_entity
      return
    end

    results = urls.map { |original_url| build_batch_result(original_url) }
    status = results.all? { |result| result[:status] == "created" } ? :created : :ok

    render json: { data: results }, status: status
  rescue ActionController::ParameterMissing => e
    render json: { errors: { e.param => ["is required"] } }, status: :unprocessable_entity
  rescue ActionController::BadRequest => e
    render json: { errors: { urls: [e.message] } }, status: :bad_request
  end

  private

  def short_url_params
    params.require(:short_url).permit(:original_url)
  end

  def normalized_batch_urls
    urls = params.require(:urls)
    unless urls.is_a?(Array)
      raise ActionController::BadRequest, "`urls` must be an array of URL strings"
    end

    urls.map { |url| url.to_s.strip }.reject(&:blank?)
  end

  def build_batch_result(original_url)
    short_url = ShortUrl.new(original_url: original_url)

    if short_url.save
      { original_url: original_url, status: "created", data: serialize_short_url(short_url) }
    else
      { original_url: original_url, status: "error", errors: short_url.errors.to_hash(true) }
    end
  end

  def serialize_short_url(short_url)
    {
      id: short_url.id,
      original_url: short_url.original_url,
      short_code: short_url.short_code,
      short_url: build_short_url(short_url),
      active: short_url.active,
      created_at: short_url.created_at,
      updated_at: short_url.updated_at
    }
  end

  def build_short_url(short_url)
    File.join(request.base_url, short_url.short_code)
  end
end

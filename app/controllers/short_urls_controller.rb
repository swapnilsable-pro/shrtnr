class ShortUrlsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :render_short_url_not_found

  def create
    result = ShortUrls::Create.call(creation_attributes)
    render_result(result, success_status: :created)
  end

  def batch
    urls = normalized_batch_urls

    if urls.empty?
      render json: { errors: { urls: ["must include at least one URL"] } }, status: :unprocessable_entity
      return
    end

    results = ShortUrls::BatchCreate.call(urls: urls)
    payload = results.map { |result| serialize_batch_result(result) }
    status = results.all?(&:success?) ? :created : :ok

    render json: { data: payload }, status: status
  rescue ActionController::ParameterMissing => e
    render json: { errors: { e.param => ["is required"] } }, status: :unprocessable_entity
  rescue ActionController::BadRequest => e
    render json: { errors: { urls: [e.message] } }, status: :bad_request
  end

  def deactivate
    result = ShortUrls::Deactivate.call(short_code: params[:short_code])
    render_result(result, success_status: :ok)
  end

  private

  def normalized_batch_urls
    urls = params.require(:urls)
    unless urls.is_a?(Array)
      raise ActionController::BadRequest, "`urls` must be an array of URL strings"
    end

    urls.map { |url| url.to_s.strip }.reject(&:blank?)
  end

  def serialized_short_url(short_url)
    ShortUrlSerializer.new(short_url, base_url: request.base_url).as_json
  end

  def serialize_batch_result(result)
    base = {
      original_url: input_original_url(result) || result.record.original_url,
      status: result.success? ? "created" : "error"
    }

    if result.success?
      base.merge(data: serialized_short_url(result.record))
    else
      base.merge(errors: result.errors.to_hash(true))
    end
  end

  def render_result(result, success_status:)
    if result.success?
      render json: { data: serialized_short_url(result.record) }, status: success_status
    else
      render json: { errors: result.errors.to_hash(true) }, status: :unprocessable_entity
    end
  end

  def short_url_params
    params.require(:short_url).permit(:original_url)
  end

  def creation_attributes
    short_url_params.to_h.symbolize_keys
  end

  def input_original_url(result)
    return unless result.input.is_a?(Hash)

    result.input.with_indifferent_access[:original_url]
  end

  def render_short_url_not_found
    render json: { errors: { short_url: ["not found"] } }, status: :not_found
  end
end

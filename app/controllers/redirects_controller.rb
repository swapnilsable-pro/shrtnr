class RedirectsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :render_short_url_not_found

  def show
    result = ShortUrls::Resolve.call(short_code: params[:short_code])

    if result.success?
      redirect_to result.record.original_url, allow_other_host: true
    else
      render json: { errors: result.errors.to_hash(true) }, status: :gone
    end
  end

  private

  def render_short_url_not_found
    render json: { errors: { short_url: ["not found"] } }, status: :not_found
  end
end

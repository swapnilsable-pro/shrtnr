class ShortUrlsController < ApplicationController
  def create
    short_url = ShortUrl.new(short_url_params)

    if short_url.save
      render json: { data: serialize_short_url(short_url) }, status: :created
    else
      render json: { errors: short_url.errors.to_hash(true) }, status: :unprocessable_entity
    end
  end

  private

  def short_url_params
    params.require(:short_url).permit(:original_url)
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

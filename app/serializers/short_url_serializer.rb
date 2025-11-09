class ShortUrlSerializer
  def initialize(short_url, base_url:)
    @short_url = short_url
    @base_url = base_url
  end

  def as_json(*)
    {
      id: short_url.id,
      original_url: short_url.original_url,
      short_code: short_url.short_code,
      short_url: short_link,
      active: short_url.active,
      deactivated_at: short_url.deactivated_at,
      created_at: short_url.created_at,
      updated_at: short_url.updated_at
    }
  end

  private

  attr_reader :short_url, :base_url

  def short_link
    "#{base_url.to_s.sub(%r{/\z}, "")}/r/#{short_url.short_code}"
  end
end

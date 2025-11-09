module ShortUrls
  class Resolve
    def self.call(short_code:)
      new(short_code: short_code).call
    end

    def initialize(short_code:)
      @short_code = short_code.to_s.downcase
    end

    def call
      short_url = find_short_url

      if short_url.active?
        short_url.track_click!
      else
        short_url.errors.add(:short_url, "is inactive")
      end

      Result.new(record: short_url, input: { short_code: short_code })
    end

    private

    attr_reader :short_code

    def find_short_url
      ShortUrl.find_by!(short_code: short_code)
    end
  end
end

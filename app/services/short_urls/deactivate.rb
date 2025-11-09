module ShortUrls
  class Deactivate
    def self.call(short_code:)
      new(short_code: short_code).call
    end

    def initialize(short_code:)
      @short_code = short_code.to_s.downcase
    end

    def call
      short_url = find_short_url
      short_url.deactivate

      Result.new(record: short_url, input: { short_code: short_code })
    end

    private

    attr_reader :short_code

    def find_short_url
      ShortUrl.find_by!(short_code: short_code)
    end
  end
end

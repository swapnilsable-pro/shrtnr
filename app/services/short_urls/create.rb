module ShortUrls
  class Create
    def self.call(attributes)
      new(attributes).call
    end

    def initialize(attributes)
      @attributes = attributes.to_h
    end

    def call
      short_url = ShortUrl.new(attributes)
      short_url.save

      Result.new(record: short_url, input: attributes)
    end

    private

    attr_reader :attributes
  end
end

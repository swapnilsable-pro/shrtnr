module ShortUrls
  class BatchCreate
    def self.call(urls:)
      new(urls).call
    end

    def initialize(urls)
      @urls = Array(urls)
    end

    def call
      urls.map { |url| Create.call(original_url: url) }
    end

    private

    attr_reader :urls
  end
end

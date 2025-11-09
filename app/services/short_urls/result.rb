module ShortUrls
  class Result
    attr_reader :record, :input

    def initialize(record:, input: {})
      @record = record
      @input = input
    end

    def success?
      record.errors.empty?
    end

    def errors
      record.errors
    end
  end
end

module Api
  class PaginationService
    DEFAULT_LIMIT = 20
    MAX_LIMIT = 100

    Result = Struct.new(
      :records,
      :pagination,
      keyword_init: true
    )

    def initialize(collection, params = {})
      @collection = collection
      @params = params
    end

    def call
      pagy, records = Pagy::Offset.new(
        count: collection.count,
        page: page,
        limit: limit
      ).then do |pagy|
        [pagy, collection.offset(pagy.offset).limit(pagy.limit)]
      end

      Result.new(
        records: records,
        pagination: pagination_metadata(pagy)
      )
    end

    private

    attr_reader :collection, :params

    def page
      value = params[:page].presence || 1
      Integer(value)
    rescue ArgumentError, TypeError
      1
    end

    def limit
      value = params[:per_page].presence || DEFAULT_LIMIT
      [[Integer(value), 1].max, MAX_LIMIT].min
    rescue ArgumentError, TypeError
      DEFAULT_LIMIT
    end

    def pagination_metadata(pagy)
      {
        current_page: pagy.page,
        total_pages: pagy.pages,
        total_count: pagy.count,
        per_page: pagy.limit,
        next_page: pagy.next,
        previous_page: pagy.previous
      }
    end
  end
end
# frozen_string_literal: true

module Tangerino
  # Wraps a Spring-style page returned by the "find-all"/list endpoints:
  #
  #   { "content" => [...], "number" => 0, "size" => 20, "totalPages" => 3,
  #     "totalElements" => 50, "first" => true, "last" => false }
  #
  # A Page is Enumerable over the records of *this* page. Use #next_page or
  # #auto_paging_each to walk the following ones.
  class Page
    include Enumerable

    attr_reader :data, :params

    # fetcher - callable that receives params and returns a raw page Hash
    def initialize(data, params: {}, fetcher: nil, page_base: nil)
      @data = data || {}
      @params = params || {}
      @fetcher = fetcher
      @page_base = page_base
    end

    def records = data.is_a?(Array) ? data : Array(data["content"])
    alias content records
    alias to_a records

    def each(&) = records.each(&)
    def size = records.size
    def empty? = records.empty?

    def number = data.is_a?(Hash) ? data["number"] : nil
    def total_pages = data.is_a?(Hash) ? data["totalPages"] : nil
    def total_elements = data.is_a?(Hash) ? data["totalElements"] : records.size

    def last?
      return true if data.is_a?(Array) || records.empty?
      return data["last"] unless data["last"].nil?
      return number + 1 >= total_pages if number && total_pages

      true
    end

    def next_page?
      !last? && !@fetcher.nil?
    end

    # Fetches the following page. Some Tangerino endpoints take a 1-based "page"
    # param (page=0 and page=1 both return the first page) while the response
    # "number" is 0-based; others are 0-based. The first time the API returns the
    # same page again, we switch to 1-based and remember it for the next pages.
    def next_page
      return nil unless next_page?

      current = number || params[:page].to_i
      base = @page_base || 0
      data = @fetcher.call(next_params = params.merge(page: current + 1 + base))

      if @page_base.nil? && number && data.is_a?(Hash) && data["number"] == number
        base = 1
        data = @fetcher.call(next_params = params.merge(page: current + 1 + base))
      end

      self.class.new(data, params: next_params, fetcher: @fetcher, page_base: base)
    end

    # Yields every record of this page and all following pages.
    def auto_paging_each(&)
      return enum_for(:auto_paging_each) unless block_given?

      page = self
      seen = []
      while page
        break if page.number && seen.include?(page.number) # API ignored the page param

        seen << page.number
        page.each(&)
        page = page.next_page
      end
    end

    def inspect
      "#<#{self.class.name} number=#{number.inspect} size=#{size} total_elements=#{total_elements.inspect} " \
        "total_pages=#{total_pages.inspect}>"
    end
  end
end

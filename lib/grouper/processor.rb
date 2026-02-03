require 'csv'
require_relative 'union_find'
require_relative 'matchers/email_matcher'
require_relative 'matchers/phone_matcher'
require_relative 'matchers/combined_matcher'

module Grouper
  class Processor
    MATCHERS = {
      same_email: Matchers::EmailMatcher,
      same_phone: Matchers::PhoneMatcher,
      same_email_or_phone: Matchers::CombinedMatcher,
    }.freeze

    def process(csv_content, matching_type)
      csv = CSV.parse(csv_content, headers: true)
      rows = csv.to_a
      headers = rows.shift

      matcher = create_matcher(matching_type)
      columns = matcher.relevant_columns(headers)

      value_to_rows = build_index(rows, matcher, columns)
      uf = union_matching_rows(rows.size, value_to_rows)

      root_to_id = {}
      next_id = 0

      grouped_rows = rows.each_index.map do |idx|
        root = uf.find(idx)
        root_to_id[root] ||= (next_id += 1)
        [root_to_id[root], *rows[idx]]
      end

      { headers: ['GroupId'] + headers, rows: grouped_rows }
    end

    def process_file(input_path, matching_type)
      process(File.read(input_path), matching_type)
    end

    private

    def create_matcher(matching_type)
      matcher_class = MATCHERS[matching_type.to_sym]
      raise ArgumentError, "Unknown matching type: #{matching_type}" unless matcher_class

      matcher_class.new
    end

    def build_index(rows, matcher, columns)
      value_to_rows = Hash.new { |hash, key| hash[key] = [] }

      rows.each_with_index do |row, idx|
        matcher.extract_values(row, columns).each { value_to_rows[it] << idx }
      end

      value_to_rows
    end

    def union_matching_rows(size, value_to_rows)
      uf = UnionFind.new(size)

      value_to_rows.each_value do |indices|
        indices.each_cons(2) { |a, b| uf.union(a, b) }
      end

      uf
    end
  end
end

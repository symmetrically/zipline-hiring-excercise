module Grouper
  module Matchers
    class Base
      def relevant_columns(headers)
        headers.each_index.select { headers[it].to_s.downcase.include?(header_keyword) }
      end

      def extract_values(row, column_indices)
        column_indices.filter_map { normalize_value(row[it]) }
      end

      private

      def header_keyword
        raise NotImplementedError, "#{self.class} must implement #header_keyword"
      end

      def normalize_value(_value)
        raise NotImplementedError, "#{self.class} must implement #normalize_value"
      end
    end
  end
end

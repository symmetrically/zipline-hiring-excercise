require_relative 'email_matcher'
require_relative 'phone_matcher'

module Grouper
  module Matchers
    class CombinedMatcher
      def initialize
        @email_matcher = EmailMatcher.new
        @phone_matcher = PhoneMatcher.new
      end

      def relevant_columns(headers)
        {
          email: @email_matcher.relevant_columns(headers),
          phone: @phone_matcher.relevant_columns(headers),
        }
      end

      def extract_values(row, columns)
        emails = @email_matcher.extract_values(row, columns[:email]).map { "email:#{it}" }
        phones = @phone_matcher.extract_values(row, columns[:phone]).map { "phone:#{it}" }
        emails + phones
      end
    end
  end
end

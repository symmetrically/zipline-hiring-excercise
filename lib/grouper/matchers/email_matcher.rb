# lib/grouper/matchers/email_matcher.rb
require_relative 'base'
require_relative '../normalizer'

module Grouper
  module Matchers
    class EmailMatcher < Base
      private

      def header_keyword = 'email'

      def normalize_value(value) = Normalizer.normalize_email(value)
    end
  end
end

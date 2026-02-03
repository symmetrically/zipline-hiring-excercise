# lib/grouper/matchers/phone_matcher.rb
require_relative 'base'
require_relative '../normalizer'

module Grouper
  module Matchers
    class PhoneMatcher < Base
      private

      def header_keyword = 'phone'

      def normalize_value(value) = Normalizer.normalize_phone(value)
    end
  end
end

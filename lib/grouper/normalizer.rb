# lib/grouper/normalizer.rb
module Grouper
  module Normalizer
    module_function

    def normalize_phone(value)
      return nil if blank?(value)

      digits = value.gsub(/\D/, '')
      return nil unless digits.length.between?(10, 11)

      digits = digits[1..] if digits.length == 11 && digits.start_with?('1')
      return nil unless digits.length == 10

      digits
    end

    def normalize_email(value)
      return nil if blank?(value)

      value.strip.downcase
    end

    def blank?(value)
      value.nil? || value.strip.empty?
    end
  end
end

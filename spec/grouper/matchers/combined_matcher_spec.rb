require_relative '../../../lib/grouper/matchers/combined_matcher'

RSpec.describe Grouper::Matchers::CombinedMatcher do
  subject(:matcher) { described_class.new }

  describe '#relevant_columns' do
    it 'returns a hash with both email and phone column indices' do
      headers = %w[Name Email Phone]
      result = matcher.relevant_columns(headers)
      expect(result).to eq({ email: [1], phone: [2] })
    end

    it 'handles multiple columns of each type' do
      headers = %w[Name Email1 Phone1 Email2 Phone2]
      result = matcher.relevant_columns(headers)
      expect(result).to eq({ email: [1, 3], phone: [2, 4] })
    end
  end

  describe '#extract_values' do
    it 'extracts both email and phone values with namespace prefixes' do
      row = ['John', 'john@home.com', '(555) 123-4567']
      columns = { email: [1], phone: [2] }
      values = matcher.extract_values(row, columns)
      expect(values).to contain_exactly('email:john@home.com', 'phone:5551234567')
    end

    it 'handles rows with only email' do
      row = ['John', 'john@home.com', '']
      columns = { email: [1], phone: [2] }
      values = matcher.extract_values(row, columns)
      expect(values).to eq(['email:john@home.com'])
    end

    it 'handles rows with only phone' do
      row = ['John', '', '(555) 123-4567']
      columns = { email: [1], phone: [2] }
      values = matcher.extract_values(row, columns)
      expect(values).to eq(['phone:5551234567'])
    end
  end
end

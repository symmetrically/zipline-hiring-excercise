require_relative '../../lib/grouper/matchers/email_matcher'
require_relative '../../lib/grouper/matchers/phone_matcher'

RSpec.describe 'Field Matchers' do
  shared_examples 'a field matcher' do |test_values|
    describe '#relevant_columns' do
      it 'finds columns containing keyword (case-insensitive)' do
        keyword = test_values[:keyword]
        expect(matcher.relevant_columns(['Name', keyword.capitalize, 'Other'])).to eq([1])
        expect(matcher.relevant_columns(['Name', "#{keyword}1", "#{keyword}2", 'Other'])).to eq([1, 2])
        expect(matcher.relevant_columns(%w[Name Other])).to eq([])
      end
    end

    describe '#extract_values' do
      it 'extracts and normalizes values, skipping empty ones' do
        row = ['John', test_values[:input], 'other']
        expect(matcher.extract_values(row, [1])).to eq([test_values[:normalized]])

        row_multi = ['John', test_values[:input], test_values[:input2], 'other']
        values = matcher.extract_values(row_multi, [1, 2])
        expect(values).to contain_exactly(test_values[:normalized], test_values[:normalized2])

        row_empty = ['John', '', test_values[:input]]
        expect(matcher.extract_values(row_empty, [1, 2])).to eq([test_values[:normalized]])
      end
    end
  end

  describe Grouper::Matchers::EmailMatcher do
    subject(:matcher) { described_class.new }

    it_behaves_like 'a field matcher', {
      keyword: 'email',
      input: 'John@Home.COM',
      normalized: 'john@home.com',
      input2: 'john@work.com',
      normalized2: 'john@work.com',
    }
  end

  describe Grouper::Matchers::PhoneMatcher do
    subject(:matcher) { described_class.new }

    it_behaves_like 'a field matcher', {
      keyword: 'phone',
      input: '(555) 123-4567',
      normalized: '5551234567',
      input2: '1-555-987-6543',
      normalized2: '5559876543',
    }
  end
end

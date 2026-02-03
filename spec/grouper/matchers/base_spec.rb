require_relative '../../../lib/grouper/matchers/base'

RSpec.describe Grouper::Matchers::Base do
  describe '#relevant_columns' do
    it 'raises NotImplementedError when header_keyword not implemented' do
      matcher = described_class.new
      expect { matcher.relevant_columns(%w[Name Email]) }.to raise_error(NotImplementedError)
    end
  end

  describe '#extract_values' do
    it 'raises NotImplementedError when normalize_value not implemented' do
      matcher = described_class.new
      expect { matcher.extract_values(%w[John john@home.com], [1]) }.to raise_error(NotImplementedError)
    end
  end
end

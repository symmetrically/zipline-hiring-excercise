require_relative '../../lib/grouper/normalizer'

RSpec.describe Grouper::Normalizer do
  describe '.normalize_phone' do
    it 'normalizes various formats to 10 digits' do
      {
        '(555) 123-4567' => '5551234567',
        '555.123.4567' => '5551234567',
        '1-555-123-4567' => '5551234567',
        '15551234567' => '5551234567',
      }.each { |input, expected| expect(described_class.normalize_phone(input)).to eq(expected) }
    end

    it 'returns nil for invalid inputs' do
      [nil, '', '   ', '123', '123456789012'].each do |input|
        expect(described_class.normalize_phone(input)).to be_nil
      end
    end
  end

  describe '.normalize_email' do
    it 'downcases and strips whitespace' do
      expect(described_class.normalize_email('John@Home.COM')).to eq('john@home.com')
      expect(described_class.normalize_email('  john@home.com  ')).to eq('john@home.com')
    end

    it 'returns nil for invalid inputs' do
      [nil, '', '   '].each { |input| expect(described_class.normalize_email(input)).to be_nil }
    end
  end
end

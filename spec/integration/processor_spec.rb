require_relative '../../lib/grouper/processor'

RSpec.describe 'Integration: Processor with input files' do
  let(:processor) { Grouper::Processor.new }
  let(:sample_dir) { File.expand_path('../../sample', __dir__) }
  let(:input1_path) { File.join(sample_dir, 'input1.csv') }
  let(:input2_path) { File.join(sample_dir, 'input2.csv') }
  let(:input3_path) { File.join(sample_dir, 'input3.csv') }

  describe 'input1.csv' do
    it 'groups rows with matching emails' do
      rows = processor.process_file(input1_path, :same_email)[:rows]

      # Row 1 (Jane) and Row 6 (Smith) share janes@home.com
      expect(rows[1][0]).to eq(rows[6][0])
      # Row 0 (John) has different email
      expect(rows[0][0]).not_to eq(rows[1][0])
    end

    it 'groups rows with matching phones (normalized)' do
      rows = processor.process_file(input1_path, :same_phone)[:rows]

      # Row 0 (555-123-4567) and Row 1 (555-123-4567) match
      expect(rows[0][0]).to eq(rows[1][0])
      # Row 2 (444.123.4567) and Row 5 (14441234567) match after normalization
      expect(rows[2][0]).to eq(rows[5][0])
      # Different phones stay separate
      expect(rows[0][0]).not_to eq(rows[3][0])
    end
  end

  describe 'input2.csv' do
    it 'groups all transitively connected rows together' do
      rows = processor.process_file(input2_path, :same_email_or_phone)[:rows]

      # Rows 0-4 connected transitively through shared emails/phones
      group_ids = rows[0..4].map { |row| row[0] }
      expect(group_ids.uniq.size).to eq(1)

      # Row 5 (Jill) has no shared email/phone - stays separate
      expect(rows[5][0]).not_to eq(rows[0][0])
    end
  end

  describe 'output format' do
    it 'uses GroupId as the first header' do
      result = processor.process_file(input1_path, :same_email)
      expect(result[:headers].first).to eq('GroupId')
    end

    it 'assigns sequential group IDs starting from 1' do
      result = processor.process_file(input1_path, :same_email)
      group_ids = result[:rows].map { |row| row[0] }.uniq.sort

      expect(group_ids.first).to eq(1)
      expect(group_ids).to eq((1..group_ids.size).to_a)
    end
  end

  describe 'input3.csv (performance)' do
    it 'processes large file in reasonable time' do
      skip 'input3.csv not found' unless File.exist?(input3_path)

      start_time = Time.now
      result = processor.process_file(input3_path, :same_email_or_phone)
      elapsed = Time.now - start_time

      expect(result[:rows]).not_to be_empty
      expect(elapsed).to be < 5.0
    end
  end
end

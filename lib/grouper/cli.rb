require 'thor'
require 'csv'
require_relative 'processor'

module Grouper
  class CLI < Thor
    desc 'process INPUT_FILE MATCHING_TYPE', 'Group CSV rows by matching criteria'
    long_desc <<~LONGDESC
      Groups rows in a CSV file that may represent the same person.

      MATCHING_TYPE can be:
        same_email          - Match by email address
        same_phone          - Match by phone number
        same_email_or_phone - Match by email OR phone

      Examples:
        grouper process sample/input1.csv same_email
        grouper process sample/input1.csv same_phone -o output.csv
    LONGDESC
    option :output, aliases: '-o', desc: 'Output file (default: STDOUT)'
    def process(input_file, matching_type)
      unless File.exist?(input_file)
        say "Error: File not found: #{input_file}", :red
        exit 1
      end

      valid_types = %w[same_email same_phone same_email_or_phone]
      unless valid_types.include?(matching_type)
        say "Error: Invalid matching type '#{matching_type}'", :red
        say "Valid types: #{valid_types.join(', ')}", :yellow
        exit 1
      end

      processor = Processor.new
      result = processor.process_file(input_file, matching_type.to_sym)

      output_csv(result, options[:output])
    rescue StandardError => e
      say "Error: #{e.message}", :red
      exit 1
    end

    desc 'version', 'Show version'
    def version
      say "grouper #{Grouper::VERSION}"
    end

    default_task :process

    private

    def output_csv(result, output_path)
      csv_output = CSV.generate do |csv|
        csv << result[:headers]
        result[:rows].each { csv << it }
      end

      if output_path
        File.write(output_path, csv_output)
        say "Output written to #{output_path}", :green
      else
        puts csv_output
      end
    end
  end
end

# Grouper

A Ruby CLI tool that finds duplicate people in CSV files by matching email addresses and phone numbers.

## What it does

Got a CSV with contact info where the same person might appear multiple times with slightly different data? Grouper identifies which rows likely belong to the same person and assigns them a shared group ID.

For example, these two rows would be grouped together (same email):
- John Smith, john@example.com
- Johnny Smith, john@example.com

## Quick start

```bash
# Install dependencies
bundle install

# Run it
./bin/grouper process sample/input1.csv same_email
```

## Usage

```bash
./bin/grouper process <input_file> <matching_type> [options]
```

### Matching types

- `same_email` — Group rows that share an email address
- `same_phone` — Group rows that share a phone number
- `same_email_or_phone` — Group rows that share either (connected transitively)

### Examples

```bash
# Match by email only
./bin/grouper process contacts.csv same_email

# Match by phone only
./bin/grouper process contacts.csv same_phone

# Match by email OR phone (if A shares email with B, and B shares phone with C, all three group together)
./bin/grouper process contacts.csv same_email_or_phone

# Save output to a file
./bin/grouper process contacts.csv same_email -o grouped.csv
```

## Output format

The tool outputs a CSV with all original columns plus a `GroupId` column at the front. Rows representing the same person share the same group ID.

```
GroupId,FirstName,LastName,Phone,Email
1,John,Smith,555-123-4567,john@example.com
1,Johnny,Smith,555-123-4567,johnny@work.com
2,Jane,Doe,555-987-6543,jane@example.com
```

Group IDs are sequential integers starting from 1.

## How matching works

### Phone normalization

Phone numbers are cleaned up before comparison:
- All non-digits are stripped
- Leading country code "1" is removed
- Must be exactly 10 digits to be valid

So `(555) 123-4567`, `555.123.4567`, and `1-555-123-4567` all become `5551234567` and will match each other.

### Email normalization

Emails are lowercased and trimmed, so `John@Example.com` matches `john@example.com`.

### Column detection

The tool automatically finds email and phone columns by looking for "email" or "phone" in the header names. It handles multiple columns of each type (like `Email1`, `Email2`, `Phone`, `Mobile`).

## Running tests

```bash
# Run the test suite
bundle exec rspec

# With detailed output
bundle exec rspec --format documentation

# Check code style
bundle exec rubocop
```

## How it works under the hood

The tool uses a Union-Find data structure (also called Disjoint Set Union) to efficiently group rows:

1. Parse the CSV and identify which columns contain emails/phones
2. Build an index mapping each normalized value to the rows that contain it
3. Union all rows that share any value
4. Assign sequential group IDs and output the result

This runs in nearly linear time, so it handles large files well.

## Requirements

- Ruby 3.4.4
- Dependencies managed via Bundler

## Author

Sadan Masroor

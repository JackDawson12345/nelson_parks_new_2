# frozen_string_literal: true

require "csv"
require "open-uri"

namespace :users do
  desc "Import Devise users from CSV (local path or URL)"
  task :import, [:csv_path] => :environment do |_task, args|
    csv_source = args[:csv_path]

    abort "Usage: rails users:import[path_or_url]" if csv_source.blank?

    file =
      if csv_source.start_with?("http")
        URI.open(csv_source, "User-Agent" => "Ruby/#{RUBY_VERSION}")
      else
        abort "File not found: #{csv_source}" unless File.exist?(csv_source)
        File.open(csv_source)
      end

    created = 0
    skipped = 0
    failed  = 0

    park_map = {
      'Sycamores'    => 3,
      'Bell Aire'    => 2,
      'Florida Keys' => 1
    }

    CSV.foreach(file, headers: true) do |row|
      email       = row['email_address']&.strip&.downcase
      password    = SecureRandom.hex(16)
      park_name   = row['park_name']
      plot_number = row['plot_number']
      first_name  = row['first_name']
      last_name   = row['last_name']

      if email.blank?
        skipped += 1
        puts "Skipped row: missing email"
        next
      end

      if User.exists?(email: email)
        skipped += 1
        puts "Skipped #{email}: already exists"
        next
      end

      user = User.create(
        email: email,
        password: password,
        password_confirmation: password,
        full_name: [first_name, last_name].compact.join(' ')
      )

      if user.persisted?
        created += 1

        park_id = park_map[park_name]

        if park_id
          Pitch.create(
            pitch_number: plot_number,
            park_id: park_id,
            pitch_type: 'Static',
            status: 'Occupied',
            user_id: user.id
          )
        else
          puts "Warning: Unknown park '#{park_name}' for #{email}"
        end

        puts "Created #{email}"
      else
        failed += 1
        puts "Failed #{email}: #{user.errors.full_messages.join(', ')}"
      end
    end

    puts "\nImport complete"
    puts "Created: #{created}"
    puts "Skipped: #{skipped}"
    puts "Failed: #{failed}"
  end

  desc "Match Xero IDs from CSV (local path or URL)"
  task :match_xero_id, [:csv_path] => :environment do |_task, args|
    csv_source = args[:csv_path]

    abort "Usage: rails users:match_xero_id[path_or_url]" if csv_source.blank?

    file =
      if csv_source.start_with?("http")
        URI.open(csv_source, "User-Agent" => "Ruby/#{RUBY_VERSION}")
      else
        abort "File not found: #{csv_source}" unless File.exist?(csv_source)
        File.open(csv_source)
      end

    updated = 0
    skipped = 0

    CSV.foreach(file, headers: true) do |row|
      email   = row['email_address']&.strip&.downcase
      xero_id = row['user_id']

      if email.blank?
        skipped += 1
        next
      end

      user = User.find_by(email: email)

      if user
        user.update(xero_id: xero_id)
        updated += 1
        puts "#{user.email} updated"
      else
        skipped += 1
        puts "Skipped #{email}: user not found"
      end
    end

    puts "\nMatch complete"
    puts "Updated: #{updated}"
    puts "Skipped: #{skipped}"
  end
end
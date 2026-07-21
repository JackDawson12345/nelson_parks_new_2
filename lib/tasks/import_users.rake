# frozen_string_literal: true

require "csv"

namespace :users do
  desc "Imports Pitches. Usage: rails users:import[tmp/Florida_keys_gas.csv]"
  task :pitches_import, [:csv_path] => :environment do |_task, args|
    csv_path = args[:csv_path]

    abort "Usage: rails users:import[path/to/users.csv]" if csv_path.blank?
    abort "File not found: #{csv_path}" unless File.exist?(csv_path)

    CSV.foreach(csv_path, headers: true) do |row|
      pitch = row['Pitch']
      park_name = 'Florida Keys'
      park = Park.where(name: park_name).first

      Pitch.create(pitch_number: pitch, park_id: park.id, pitch_type: 'Static', status: 'Occupied')

    end


  end

  desc "Imports users. Usage: rails users:users_import[tmp/Bell_Aire.csv]"
  task :users_import, [:csv_path] => :environment do |_task, args|
    csv_path = args[:csv_path]

    abort "Usage: rails users:users_import[path/to/users.csv]" if csv_path.blank?
    abort "File not found: #{csv_path}" unless File.exist?(csv_path)

    park = Park.find_by!(name: "Florida Keys")

    CSV.foreach(csv_path, headers: true) do |row|
      pitch_number = row["Pitch"]&.strip
      email = row["Email address "]&.strip&.downcase&.delete(" ")
      title = row["Title"]&.strip
      surname = row["Surname"]&.strip
      full_name = [title, surname].compact_blank.join(" ")

      if surname.blank?
        puts "Skipped pitch #{pitch_number}: no surname"
        next
      end

      if pitch_number.blank?
        puts "Skipped #{full_name}: no pitch number"
        next
      end

      pitch = Pitch.find_by(
        park_id: park.id,
        pitch_number: pitch_number
      )

      unless pitch
        puts "Skipped #{email.presence || full_name}: pitch #{pitch_number} not found"
        next
      end

      username_surname = surname.downcase.gsub(/[^a-z0-9]/, "")
      username = "#{username_surname}#{pitch_number}fk"

      if User.exists?(username: username)
        puts "Skipped pitch #{pitch_number}: username #{username} already exists"
        next
      end

      email_already_exists =
        email.present? && User.where("LOWER(email) = ?", email).exists?

      user_email = email_already_exists ? nil : email
      password = SecureRandom.base58(16)

      user = User.create!(
        email: user_email,
        username: username,
        password: password,
        password_confirmation: password,
        full_name: full_name
      )

      pitch.update!(user: user)

      puts "Created user #{user.username} and assigned pitch #{pitch.pitch_number}"

      if email_already_exists
        puts "Email skipped because #{email} already exists"
      elsif user.email.present?
        puts "Email: #{user.email}"
      else
        puts "No email supplied"
      end

      puts "Password: #{password}"
    rescue ActiveRecord::RecordInvalid => e
      identifier = username.presence || email.presence || full_name
      puts "Failed to create #{identifier}: #{e.record.errors.full_messages.join(', ')}"
    end
  end
end
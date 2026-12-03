require 'readline'
require 'date'
require 'zip'
require 'fileutils'
require 'open-uri'
require 'openssl'
require 'csv'

URL = "https://lpo.dt.navy.mil/historical/weather/north_moor.zip"
EXTRACT_DIR = './extracted_file'
@file_path = nil
@raw_data = []
@medians = {}
@means = {}
@raw_data_by_types = {
  wind_speed: [],
  air_temperature: [],
  pressure: []
}

def download_file
  FileUtils.mkdir_p(EXTRACT_DIR)


  URI.open(URL, ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE) do |downloaded_file|
    Zip::File.open(downloaded_file.path) do |zip_file|
      zip_file.each do |entry|
        @file_path = File.join(EXTRACT_DIR, entry.name)
        FileUtils.mkdir_p(File.dirname(@file_path))
        entry.extract(@file_path) { true }
      end
    end
  puts "Done! Files extracted to #{EXTRACT_DIR}"
  end
end

def process_data(start_date, end_date)
  start_date.upto(end_date) do |date|
    get_data_from_file(date)
  end
  extract_to_weather_types

  process_medians
  process_means
end

def get_data_from_file(date)
  puts "Started extracting raw data."
  File.foreach(@file_path) do |line|
    raw_line = line.chomp
    next if raw_line.strip.empty?

    values = raw_line.split(/\s*,\s*/)

    if values.size == 8
      begin
        line_date = Date.parse(values[0])

        if line_date == date
          @raw_data << values
        end
      rescue Date::Error
        next
      end
    end
  end
  puts "Ended extracting raw data."
end


def extract_to_weather_types
  puts "Started extracting weather types data."

  @raw_data.each do |line|
    @raw_data_by_types[:wind_speed] << line[1] unless line[1] == "NULL"
    @raw_data_by_types[:air_temperature] << line[5] unless line[5] == "NULL"
    @raw_data_by_types[:pressure] << line[4] unless line[4] == "NULL"
  end
end

def calculate_median data_array
  array_size = data_array.size
  data_array.sort!

  if array_size.odd?
    return data_array[array_size/2]
  else
    value1 = (data_array[array_size/2]).to_f.round(2)
    value2 = (data_array[array_size/2-1]).to_f.round(2)
    return (value1 + value2)/2
  end
end

def process_medians
  @medians[:wind_speed] = calculate_median(@raw_data_by_types[:wind_speed])
  @medians[:air_temperature] = calculate_median(@raw_data_by_types[:air_temperature])
  @medians[:pressure] = calculate_median(@raw_data_by_types[:pressure])
  puts "Median wind speed: #{@medians[:wind_speed]}"
  puts "Median air temperature: #{@medians[:air_temperature]}"
  puts "Median pressure: #{@medians[:pressure]}"
end

def process_means
  @means[:wind_speed] = calculate_mean(@raw_data_by_types[:wind_speed])
  @means[:air_temperature] = calculate_mean(@raw_data_by_types[:air_temperature])
  @means[:pressure] = calculate_mean(@raw_data_by_types[:pressure])

  puts "Mean wind speed: #{@means[:wind_speed]}"
  puts "Mean air temperature: #{@means[:air_temperature]}"
  puts "Mean pressure: #{@means[:pressure]}"
end

def calculate_mean data_array
  result = data_array.reduce(0) do |total, item|
    total += item.to_f.round(2)
  end
  (result / data_array.size).round(2)
end

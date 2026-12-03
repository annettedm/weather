require 'date'

DATA_START_DATE = Date.parse('2015-05-13')
DATA_END_DATE = Date.parse('2025-08-20')

def query_user_for_date_range
  start_date = nil
  end_date = nil

  start_date = query_user_for_start_date

  end_date = query_user_for_end_date(start_date)

  return start_date, end_date
end

def query_user_for_start_date
  start_date = nil

  until start_date.is_a?(Date)
    puts "Enter a start date for the investigation. Start date should be no earlier than #{DATA_START_DATE.strftime("%B %-d, %Y")}."

    input = gets.chomp

    exit if ['quit', 'exit', 'q', 'x'].include?(input)

    begin
      parsed = Date.parse(input)

      start_date = parsed if validate_start_date(parsed)
    rescue Date::Error
      puts "Invalid data input. Please try again."
    end
  end
  start_date
end

def query_user_for_end_date start_date
  end_date = nil

  until end_date.is_a? Date
    puts "Enter an end date. It should be equal or more than the start date. The end date should be no later than #{DATA_END_DATE.strftime("%B %-d, %Y")}."

    input = gets.chomp
    exit if ['quit', 'exit', 'q', 'x'].include?(input)

    begin
      parsed = Date.parse input

      end_date = parsed if validate_end_date(start_date, parsed)
    rescue Date::Error
      puts "Invalid data input. Please try again."
    end
  end
  end_date
end

def validate_start_date date
  if date < DATA_START_DATE || date > DATA_END_DATE
    puts "Invalid input. Date should be equal or later than #{DATA_START_DATE.strftime("%B %-d, %Y")} and no later that #{DATA_END_DATE.strftime("%B %-d, %Y")}."
    return false
  else
    return true
  end
end

def validate_end_date(start_date, end_date)
  if end_date > DATA_END_DATE
    puts "Invalid input. Date should not be later than #{DATA_END_DATE.strftime("%B %-d, %Y")}."
    return false
  elsif end_date < start_date
    puts 'Invalid input. End date should be equal or greater than start date.'
    return false
  end
  true
end

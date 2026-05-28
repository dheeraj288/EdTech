require 'rails_helper'

module BxBlockAppointmentManagement
  RSpec.describe TimeSlotsCalculator do
    subject(:calculator) { described_class.new }
    describe '#calculate_time_slots' do
      context 'when provided valid inputs' do
        it 'calculates time slots correctly for a single slot duration' do
          start_time = '09:00 AM'
          end_time = '10:00 AM'
          slot_duration = 30.minutes

          expected_slots = [
            {:booked_status=>false, :from=>"09:00 AM", :sno=>"1", :to=>"03:00 PM"}
          ]

          expect(calculator.calculate_time_slots(start_time, end_time, slot_duration)).to eq(expected_slots)
        end

        it 'calculates time slots correctly for multiple slot durations' do
          start_time = '09:30AM'
          end_time = '01:00 PM'
          slot_duration = 60.minutes

          expected_slots = [
            {:booked_status=>false, :from=>"09:30 AM", :sno=>"1", :to=>"09:30 PM"}
          ]

          expect(calculator.calculate_time_slots(start_time, end_time, slot_duration)).to eq(expected_slots)
        end

        it 'returns an empty array if the total duration is less than slot duration' do
          start_time = '10:00 AM'
          end_time = '10:15 AM'
          slot_duration = 30.minutes

          expect(calculator.calculate_time_slots(start_time, end_time, slot_duration)).to be_empty
        end
      end

      context 'when provided invalid inputs' do
        it 'raises an error if start_time is invalid' do
          start_time = 'invalid_time'
          end_time = '11:00 AM'
          slot_duration = 30.minutes

          expect { calculator.calculate_time_slots(start_time, end_time, slot_duration) }.to raise_error(ArgumentError)
        end

        it 'raises an error if end_time is invalid' do
          start_time = '11:00 AM'
          end_time = 'invalid_time'
          slot_duration = 30.minutes

          expect { calculator.calculate_time_slots(start_time, end_time, slot_duration) }.to raise_error(ArgumentError)
        end
      end
    end
  end
end
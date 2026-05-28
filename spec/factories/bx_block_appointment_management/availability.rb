FactoryBot.define do
  factory :availability, class: 'BxBlockAppointmentManagement::Availability' do
    association :service_provider, factory: :account

    start_time { '09:00' }
    end_time { '17:00' }
    unavailable_start_time { '12:00' }
    unavailable_end_time { '13:00' }
    availability_date { Date.today.strftime("%d/%m/%Y") }
    timeslots { [{ "start_time": "09:00", "end_time": "10:00" }, { "start_time": "10:00", "end_time": "11:00" }] }
    available_slots_count { 8 }

    created_at { Time.now }
    updated_at { Time.now }
  end
end

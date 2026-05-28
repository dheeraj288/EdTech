require 'rails_helper'
require 'sidekiq/testing'

RSpec.describe BxBlockAppointmentManagement::CreateAvailabilityWorker, type: :worker do
  role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
  let(:service_provider) { create(:account, role_id: role.id) }
  let(:availability) { create(:availability, service_provider: service_provider, availability_date: Date.today.strftime("%d/%m/%Y")) }

  before do
    Sidekiq::Testing.fake!
  end

  describe '#perform' do
    context 'when availability is present' do
      it 'builds slots for six days in advance' do
        described_class.new.perform(availability.id)

        new_dates = (1..6).map { |i| (Date.today + i.days).strftime("%d/%m/%Y") }
        created_slots = BxBlockAppointmentManagement::Availability.where(
          service_provider_id: availability.service_provider_id,
          availability_date: new_dates
        )
        expect(created_slots.count).to eq(6)
      end
    end
  end

  describe '#build_slots' do
    it 'creates six new availability slots for consecutive days' do
      described_class.new.perform(availability.id)

      new_dates = (1..6).map { |i| (Date.today + i.days).strftime("%d/%m/%Y") }
      created_slots = BxBlockAppointmentManagement::Availability.where(
        service_provider_id: availability.service_provider_id,
        availability_date: new_dates
      )
      expect(created_slots.count).to eq(6)
    end
  end
end

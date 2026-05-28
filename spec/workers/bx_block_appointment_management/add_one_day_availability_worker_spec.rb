require 'rails_helper'
require 'sidekiq/testing'

RSpec.describe BxBlockAppointmentManagement::AddOneDayAvailabilityWorker, type: :worker do
  role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
  let(:service_provider) { create(:account, role_id: role.id) }
  let(:availability) { create(:availability, service_provider: service_provider, availability_date: Date.today.strftime("%d/%m/%Y")) }

  before do
    Sidekiq::Testing.fake!
  end

  describe '#perform' do
    context 'when availability exists' do
      it 'duplicates the availability for the next day' do
        described_class.new.perform(availability.id)
        new_availability_date = (Date.today + 1).strftime("%d/%m/%Y")
        expect(BxBlockAppointmentManagement::Availability.where(
          service_provider_id: availability.service_provider_id, 
          availability_date: new_availability_date
        ).count).to eq(1)
      end
    end

    context 'when availability is not present' do
      it 'does not create new availability if the original availability is not found' do
        non_existent_availability_id = 9999
        expect {
          described_class.new.perform(non_existent_availability_id)
        }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end

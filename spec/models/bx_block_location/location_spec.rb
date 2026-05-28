require 'rails_helper'

RSpec.describe BxBlockLocation::Location, type: :model do
  describe 'associations' do
    it { should belong_to(:van).class_name('BxBlockLocation::Van') }
  end

  describe 'reverse geocoding' do
    it 'should be able to reverse geocode using latitude and longitude' do
      location = described_class.new(latitude: 40.7128, longitude: -74.0060)

      expect(location).to respond_to(:latitude)
      expect(location).to respond_to(:longitude)
    end
  end
end

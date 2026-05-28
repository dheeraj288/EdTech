require 'rails_helper'

RSpec.describe BxBlockCatalogue::Brand, type: :model do
  subject { described_class.new(name: "BrandName", currency: "USD") }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is not valid without a name' do
      subject.name = nil
      expect(subject).to_not be_valid
      expect(subject.errors[:name]).to include("can't be blank")
    end

    it 'is not valid with a non-unique name' do
      described_class.create!(name: "BrandName", currency: "USD")
      duplicate_brand = described_class.new(name: "BrandName", currency: "INR")
      expect(duplicate_brand).to_not be_valid
      expect(duplicate_brand.errors[:name]).to include("has already been taken")
    end

    it 'is not valid with a case-sensitive duplicate name' do
      described_class.create!(name: "BrandName", currency: "USD")
      duplicate_brand = described_class.new(name: "brandname", currency: "INR")
      expect(duplicate_brand).to_not be_valid
      expect(duplicate_brand.errors[:name]).to include("has already been taken")
    end

    it 'is valid with a valid currency' do
      described_class.currencies.keys.each do |currency|
        subject.currency = currency
        expect(subject).to be_valid
      end
    end
  end
end

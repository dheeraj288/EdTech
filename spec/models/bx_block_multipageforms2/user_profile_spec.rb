require 'rails_helper'

RSpec.describe BxBlockMultipageforms2::UserProfile, type: :model do
  subject {
    described_class.new(
      first_name: 'John',
      last_name: 'Doe',
      phone_number: '1234567890',
      email: 'john.doe@example.com',
      gender: 'male',
      country: 'USA',
      industry: 'education',
      message: 'Looking forward to connecting'
    )
  }

  describe 'validations' do
    it 'is valid with all attributes' do
      expect(subject).to be_valid
    end

    it 'is invalid without a first_name' do
      subject.first_name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:first_name]).to include("can't be blank")
    end

    it 'is invalid without a last_name' do
      subject.last_name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:last_name]).to include("can't be blank")
    end

    it 'is invalid without a phone_number' do
      subject.phone_number = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:phone_number]).to include("can't be blank")
    end

    it 'is invalid without an email' do
      subject.email = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:email]).to include("can't be blank")
    end

    it 'is invalid without a gender' do
      subject.gender = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:gender]).to include("can't be blank")
    end

    it 'is invalid without a country' do
      subject.country = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:country]).to include("can't be blank")
    end

    it 'is invalid without an industry' do
      subject.industry = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:industry]).to include("can't be blank")
    end

    it 'is invalid without a message' do
      subject.message = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:message]).to include("can't be blank")
    end
  end

  describe 'enum industry' do
    it 'defines industry enum with correct values' do
      expect(described_class.industries).to include('education' => 0, 'food' => 1, 'marketing' => 2)
    end

    it 'is valid with a valid industry' do
      subject.industry = :education
      expect(subject).to be_valid

      subject.industry = :food
      expect(subject).to be_valid
    end

    it 'is invalid with an invalid industry' do
      expect { subject.industry = :invalid_industry }.to raise_error(ArgumentError)
    end
  end
end
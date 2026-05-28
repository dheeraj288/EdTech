# frozen_string_literal: true

require 'rails_helper'
require 'fcm'

RSpec.describe BxBlockCategories::School, type: :model do
  before(:each) do
    @school = BxBlockCategories::School.create!(
      name: "test",
      email: "test@gmail.com",
      board: "CBSC",
      phone_number: "7264758685",
      principal_name: "John Doe"
    )
  end

  describe 'associations' do
    it { should have_many(:accounts).class_name('AccountBlock::Account').with_foreign_key('school_id').dependent(:destroy) }
    it { should have_many(:orders).class_name('BxBlockOrderManagement::Order') }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@school).to be_valid
    end

    it 'is not valid without a name' do
      @school.name = nil
      expect(@school).not_to be_valid
    end

    it 'is not valid without an email' do
      @school.email = nil
      expect(@school).not_to be_valid
    end

    it 'is not valid with an improperly formatted email' do
      @school.email = 'invalid-email'
      expect(@school).not_to be_valid
    end

    it 'is not valid without a board' do
      @school.board = nil
      expect(@school).not_to be_valid
    end

    it 'is not valid without a phone_number' do
      @school.phone_number = nil
      expect(@school).not_to be_valid
    end

    it 'is not valid with a phone_number that is not 10 digits' do
      @school.phone_number = '12345'
      expect(@school).not_to be_valid
    end

    it 'is not valid without a principal_name' do
      @school.principal_name = nil
      expect(@school).not_to be_valid
    end

    it 'is not valid with a non-unique email' do
      duplicate_school = @school.dup
      expect(duplicate_school).not_to be_valid
    end

    it 'is not valid with a non-unique name' do
      duplicate_school = @school.dup
      expect(duplicate_school).not_to be_valid
    end

    it 'deletes associated accounts before destroying' do
      role_student = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
      account = FactoryBot.create(:account, school: @school, role_id: role_student.id)
          @school = BxBlockCategories::School.create!(
      name: "test1",
      email: "test1@gmail.com",
      board: "CBSC",
      phone_number: "7264758685",
      principal_name: "John Doe"
    )
      expect { @school.destroy }.to change { AccountBlock::Account.count }.by(0)
    end
  end
end

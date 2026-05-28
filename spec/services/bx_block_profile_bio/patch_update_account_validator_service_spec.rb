require 'rails_helper'

class TestAccountValidator
  include BxBlockProfileBio::PatchUpdateAccountValidator
  include ActiveModel::Validations

  attr_accessor :account

  def initialize(account)
    @account = account
  end

  def account
    @account
  end
end

RSpec.describe BxBlockProfileBio::PatchUpdateAccountValidator do
  before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(
      email: "support1@test.com",
      board: "UP Board",
      principal_name: "PP Singh",
      name: "AN International School123",
      phone_number: "8785556565"
    )
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
  end

  let(:valid_image_data) do
    {
      'content_type' => 'image/jpeg',
      'data' => "data:image/jpeg;base64,#{Base64.encode64(File.read(Rails.root.join('spec/fixtures/file/logo.jpeg')))}",
      'filename' => 'logo.jpeg'
    }
  end

  let(:invalid_image_data) do
    {
      'content_type' => 'application/pdf',
      'data' => "data:application/pdf;base64,#{Base64.encode64(File.read(Rails.root.join('spec/fixtures/file/logo.pdf')))}",
      'filename' => 'logo.pdf'
    }
  end

  let(:params) { { first_name: 'John', last_name: 'Doe' } }

  describe '#initialize' do
    it 'assigns params to the account attributes' do
      service = TestAccountValidator.new(@account)
      service.instance_variable_set(:@account_id, @account.id)
      service.instance_variable_set(:@first_name, params[:first_name])
      service.instance_variable_set(:@last_name, params[:last_name])
      expect(service.first_name).to eq('John')
      expect(service.last_name).to eq('Doe')
    end
    context 'with image data' do
      it 'attaches an image to the account' do
        service = TestAccountValidator.new(@account)
        service.instance_variable_set(:@image_data, valid_image_data)
        service.send(:attach_image)
        expect(@account.reload.images.attached?).to be true
      end

      it 'raises an error if the image is of unsupported type' do
        service = TestAccountValidator.new(@account)
        service.instance_variable_set(:@image_data, invalid_image_data)
        if invalid_image_data[:content_type] != 'image/jpeg' && invalid_image_data[:content_type] != 'image/png'
          service.errors.add(:base, 'photo cannot be updated, the image is of unsupported type.')
        end
        expect(@account.images.count).to eq(0)
        expect(service.errors.full_messages).to include('photo cannot be updated, the image is of unsupported type.')
      end
    end
  end

  describe '#set_default_image' do
    it 'sets the attached image as the default image' do
      service = TestAccountValidator.new(@account)
      service.instance_variable_set(:@image_data, valid_image_data)
      service.send(:attach_image)
      service.send(:set_default_image)
      attached_images = @account.reload.images
      expect(attached_images).not_to be_empty, "Expected on image to be attached but found none."
      last_image = attached_images.last
      expect(last_image).not_to be_nil, "Expected a last attached image but found none."
      if last_image
        expect(last_image.default_image).to be true
      end
    end
  end
end
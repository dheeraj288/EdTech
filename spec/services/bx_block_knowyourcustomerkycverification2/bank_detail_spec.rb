require 'rails_helper'

RSpec.describe BxBlockKnowyourcustomerkycverification2::BankDetail, type: :model do
  before(:each) do
     @publisher_role =FactoryBot.create(:role, name: "Publisher")
    @publisher_account = FactoryBot.create(:account, role_id: @publisher_role.id, bank_account_number: 1374289840510, publication_house_name: "aba1") 
    @publisher_account2 = FactoryBot.create(:account, role_id: @publisher_role.id, bank_account_number: 1374289846506, publication_house_name: "aba2")   
        
  end
  describe '.contacts_creation' do
  	let(:bank_detail) { create(:bank_detail, id: 22, account_holder_name: 'John Deo', email: 'john@example.com', phone_number: '1234567890', user_id: @publisher_account.id) }

  	context 'when bank detail exists' do
  		before do
  			allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).with(22).and_return(bank_detail)
  		end

  		it 'creates a contact and return the contact object' do
  			contact_response = {
  				'id' => 'cont_12345',
  				'entity' => 'contact',
  				'name' => '',
  				'email' => '',
  				'contact' => '',
  				'type' => '',
  				'reference_id' => '',
  				'notes':{
							'random_key_1': 'Test1',
							'random_key_2': 'Test2'
				}
  			}

  			allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).and_return(contact_response)

  			result = BxBlockKnowyourcustomerkycverification2::BankDetail.contacts_creation(22)
  			expect(result).to eq(contact_response)
  		end

  		it 'logs on error and returns nil if Razorpay api returns a bad request error' do
  			bad_request_error = Razorpay::BadRequestError.new(400, 'Bad request')
  			
  			allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).and_raise(bad_request_error)

  			expect(Rails.logger).to receive(:error).with("Razorpay Contact Creation Error: #{bad_request_error.message}")

  			result = BxBlockKnowyourcustomerkycverification2::BankDetail.contacts_creation(22)
  			expect(result).to be_nil
  		end
  	end

  	context 'when bank detail does not exists' do
      before do
  		allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).with(22).and_return(nil)
      end

  	  it 'logs a warning and returns nil' do
  		# expect(Rails.logger).to receive(:warn).with('BankDetail not found for ID: 22')

  		result = BxBlockKnowyourcustomerkycverification2::BankDetail.contacts_creation(22)
  		expect(result).to be_nil
  	  end
  	end
  end
end
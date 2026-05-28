require 'rails_helper'

RSpec.describe BxBlockKnowyourcustomerkycverification2::BankDetail, type: :model do
  before(:each) do
     @publisher_role =FactoryBot.create(:role, name: "Publisher")
    @publisher_account = FactoryBot.create(:account, role_id: @publisher_role.id, bank_account_number: 1374289840510, publication_house_name: "aba1") 
    @publisher_account2 = FactoryBot.create(:account, role_id: @publisher_role.id, bank_account_number: 1374289846506, publication_house_name: "aba2")   
        
  end
  subject {
  	described_class.new(
  		account_number: '1234567890',
  		confirm_account_number: '1234567890',
  		account_holder_name: 'John Deo',
  		ifsc_code: 'IFSC1234567',
  		pan_number: 'ABCDE1234F',
  		phone_number: '9876543210',
  		email: 'john.dio@example.com',
      user_id: @publisher_account.id
  	)
  }
  describe 'validations' do
  	it 'is valid with valid attributes' do
  	   expect(subject).to be_valid
  	end

  	it 'is not valid without an account number' do
  	   subject.account_number = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:account_number]).to include("can't be blank")
  	end
    
    it 'is not valid with an incorrectly formatted account number' do
    	subject.account_number = '123'
    	expect(subject).not_to be_valid
    	expect(subject.errors[:account_number]).to include("must be between 9 to 18 digits")
    end

    it 'is not valid without a confirm account number' do
  	   subject.confirm_account_number = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:confirm_account_number]).to include("can't be blank")
  	end

  	it 'is not valid with an incorrectly formatted confirm  account number' do
    	subject.confirm_account_number = '123'
    	expect(subject).not_to be_valid
    	expect(subject.errors[:confirm_account_number]).to include("must be between 9 to 18 digits")
    end

    # it 'is not valid if account number do not match' do
    # 	subject.confirm_account_number = '0987654321'
    # 	expect(subject).not_to be_valid
    # 	expect(subject.errors[:confirm_account_number]).to include("does not match account number")
    # end

    it 'is not valid without an account holder name' do
  	   subject.account_holder_name = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:account_holder_name]).to include("can't be blank")
  	end

  	it 'is not valid without an IFSC code' do
  	   subject.ifsc_code = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:ifsc_code]).to include("can't be blank")
  	end

  	it 'is not valid with an incorrectly formatted IFSC code' do
  		subject.ifsc_code = 'IFSC123'
    	expect(subject).not_to be_valid
    	expect(subject.errors[:ifsc_code]).to include("must be exactly 11 characters long")
  	end

  	it 'is not valid without an PAN number' do
  	   subject.pan_number = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:pan_number]).to include("can't be blank")
  	end

  	it 'is not valid with an incorrectly formatted PAN number' do
  		subject.pan_number = 'ABCDE1234'
    	expect(subject).not_to be_valid
    	expect(subject.errors[:pan_number]).to include("must be exactly 10 characters long")
  	end

  	it 'is not valid without a phone number' do
  	   subject.phone_number = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:phone_number]).to include("can't be blank")
  	end

  	it 'is not valid without an email' do
  	   subject.email = nil
  	   expect(subject).not_to be_valid
  	   expect(subject.errors[:email]).to include("can't be blank")
  	end

  	it 'is not valid with an incorrectly formatted email' do
  		subject.email = 'join.deo@'
    	expect(subject).not_to be_valid
    	expect(subject.errors[:email]).to include("is invalid")
  	end

  	it 'is not valid with a duplicate email' do
  		described_class.create(
  		    account_number: '1234567890',
  		  	confirm_account_number: '1234567890',
  			account_holder_name: 'John Doe',
  			ifsc_code: 'IFSC1234567',
  			pan_number: 'ABCDE1234F',
  			phone_number: '9876543210',
  			email: 'john.dio@example.com',
        user_id: @publisher_account2.id
  	    )
  	    expect(subject).not_to be_valid
  	    expect(subject.errors[:email]).to include("has already been taken")

  	end

  end

  describe '.contacts_creation' do
    let(:bank_detail) {create(:bank_detail, account_holder_name: 'John1 Deo', email: 'john@example.com', phone_number: '9876543210', user_id: @publisher_account.id)}
    let(:contact_url) { 'https://api.razorpay.com/v1/contacts' }
    let(:response_body) { { status: 'success', id: 'con_test_12345' }.to_json }

    context 'when bank detail is found' do
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).and_return(bank_detail)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).with(
          contact_url,
          {
            "name": bank_detail.account_holder_name,
            "email": bank_detail.email,
            "contact": bank_detail.phone_number,
            "type": "self",
            "reference_id": /^con-/,
            "notes": {
              "random_key_1": "Test1",
              "random_key_2": "Test2"
            }
          }
          ).and_return(response_body)
      end

      it 'makes a request to Razorpay with the correct parameters' do
        result = described_class.contacts_creation(bank_detail.id)
        expect(BxBlockRazorpay::Razorpay).to have_received(:razorpay_api).with(
          contact_url,
          hash_including(
            name: bank_detail.account_holder_name,
            email: bank_detail.email,
            contact: bank_detail.phone_number,
            reference_id: /^con-/
            )
          )
        expect(result).to eq(response_body)
      end
    end

    context 'when bank detail is not found' do
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).and_return(nil)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api)
      end

      it 'returns nil if bank detail is blank' do
        result = described_class.contacts_creation(bank_detail.id)
        expect(result).to be_nil
        expect(BxBlockRazorpay::Razorpay).not_to have_received(:razorpay_api)
      end
    end

    context 'when Razorpay API raises a Razorpay::BadRequestError' do
      let(:logger_double) { instance_double(ActiveSupport::Logger) }
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).with(bank_detail.id).and_return(bank_detail)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).and_raise(Razorpay::BadRequestError.new('Invalid Request', 'Some additional info'))
        allow(Rails).to receive(:logger).and_return(logger_double)
        allow(logger_double).to receive(:error)
      end

      it 'logs the error and returns nil' do
        result = described_class.contacts_creation(bank_detail.id)

        expect(result).to be_nil
        expect(logger_double).to have_received(:error).with("Razorpay Contact Creation Error: Razorpay::BadRequestError").once
      end
    end

    context 'when an unexpected error occurs' do
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).with(bank_detail.id).and_return(bank_detail)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).and_raise(Razorpay::BadRequestError, 'Invalid request')
        allow(Rails.logger).to receive(:error)
      end

      it 'logs error and returns nil' do
        result = described_class.contacts_creation(bank_detail.id)

        expect(result).to be_nil
      end
    end
  end

  describe '.fund_account_creation' do
    let(:bank_detail) {create(:bank_detail, account_holder_name: 'Jhon Deo', ifsc_code: 'IFSC0000001', account_number: '1234567890', user_id: @publisher_account.id )}
    let(:contact_id) { 'contact_id_123' }
    let(:fund_account_url) { 'https://api.razorpay.com/v1/fund_accounts' }
    let(:fund_account_response) { { id: 'fund_account_id_123' }.to_json }

    context 'when bank details found' do
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).and_return(bank_detail)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).with(
          fund_account_url,
          {
            "contact_id": contact_id,
            "account_type": "bank_account",
            "bank_account": {
              "name": bank_detail.account_holder_name,
              "ifsc": bank_detail.ifsc_code,
              "account_number": bank_detail.account_number
            }
          }
          ).and_return(fund_account_response)
      end

      it 'creates a fund account with Razorpay and updates the bank details' do
        result = described_class.fund_account_creation(contact_id, bank_detail.id)
        expect(BxBlockRazorpay::Razorpay).to have_received(:razorpay_api).with(
          fund_account_url,
          hash_including(
            "contact_id": contact_id,
            "account_type": "bank_account",
            "bank_account": {
              "name": bank_detail.account_holder_name,
              "ifsc": bank_detail.ifsc_code,
              "account_number": bank_detail.account_number
            }
          )
        )
        expect(result).to eq(fund_account_response)
        # expect(bank_detail.reload.fund_account_id).to eq('fund_account_id_123')
      end
    end

    context 'when bank detail is not found' do
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).and_return(nil)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api)
      end

      it 'do not make request to Razorpay and returns nil' do
        result = described_class.fund_account_creation(contact_id ,bank_detail.id)
        expect(result).to be_nil
        expect(BxBlockRazorpay::Razorpay).not_to have_received(:razorpay_api)
      end
    end

    context 'when Razorpay API raises a Razorpay::BadRequestError' do
      let(:logger_double) { instance_double(ActiveSupport::Logger) }
      before do
        allow(BxBlockKnowyourcustomerkycverification2::BankDetail).to receive(:find_by_id).with(bank_detail.id).and_return(bank_detail)
        allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).and_raise(Razorpay::BadRequestError.new('Invalid request', 'Some additional info'))
        allow(Rails).to receive(:logger).and_return(logger_double)
        allow(logger_double).to receive(:error)
      end

      it 'logs the error and then returns nil' do
        result = described_class.fund_account_creation(contact_id, bank_detail.id)

        expect(result).to be_nil
        expect(logger_double).to have_received(:error).with("Razorpay Fund Account Creation Error: Razorpay::BadRequestError")
      end
    end

  end

  describe '.fund_account_validation' do
    let(:fund_account_id) { 'fa_test_12345' }
    let(:amount) { 1000 }
    let(:currency) { 'INR' }
    let(:payout_url) { 'https://api.razorpay.com/v1/fund_accounts/validations' }
    let(:response_body) { { status: 'success', id: fund_account_id }.to_json }

    before do
      allow(ENV).to receive(:[]).with('RAZORPAY_BANK_ACCOUNT_NO').and_return('1234567890')

      allow(BxBlockRazorpay::Razorpay).to receive(:razorpay_api).with(
        payout_url,
        {
          "account_number": "1234567890",
          "fund_account": { "id": fund_account_id },
          "amount": amount,
          "currency": currency
        }
        ).and_return(response_body)
    end

    it 'makes a request to Razorpay with the correct parameters' do
      result = described_class.fund_account_validation(fund_account_id, amount, currency)

      expect(BxBlockRazorpay::Razorpay).to have_received(:razorpay_api).with(
        payout_url,
        {
          "account_number": "1234567890",
          "fund_account": { "id": fund_account_id },
          "amount": amount,
          "currency": currency
        }
        )
      expect(result).to eq(response_body)
    end
  end
end

module BxBlockKnowyourcustomerkycverification2
  class BankDetail < BuilderBase::ApplicationRecord
  	self.table_name = :bx_block_knowyourcustomerkycverification2_bank_details

  	EMAIL_REGEX = /\w+@\w+.{1}[a-zA-Z]{2,}/
    belongs_to :user, class_name: "AccountBlock::Account", foreign_key: :user_id 
    validates :account_number, presence: true, format: { with: /\A\d{9,18}\z/, message: "must be between 9 to 18 digits"}
    validates :confirm_account_number, presence: true, format: { with: /\A\d{9,18}\z/, message: "must be between 9 to 18 digits"}
    validates :ifsc_code, length: { is: 11, message: "must be exactly 11 characters long"}
    validates :pan_number, length: { is: 10, message: "must be exactly 10 characters long"}
    validates_presence_of :account_holder_name, :ifsc_code, :pan_number, :phone_number, :email
    validates_format_of :email, with: EMAIL_REGEX, if: Proc.new{|obj| obj.email.present?}
    validates_uniqueness_of :email, if: Proc.new{|obj| obj.email.present?}
    
    def self.contacts_creation(id)
      bank_detail = BxBlockKnowyourcustomerkycverification2::BankDetail.find_by_id(id)
       return if bank_detail.blank?

		  contact_url = 'https://api.razorpay.com/v1/contacts'
		  params = {
					"name": bank_detail.account_holder_name,
					"email": bank_detail.email,
					"contact": bank_detail.phone_number,
					"type": "self",
					"reference_id": "con-#{SecureRandom.hex(2)}",
					"notes":{
							"random_key_1": "Test1",
							"random_key_2": "Test2"
					}
			}
		begin
			contact = BxBlockRazorpay::Razorpay.razorpay_api(contact_url, params)
			# bank_detail.contact_id = contact.id
			# bank_detail.save!
			contact

		rescue Razorpay::BadRequestError => e
          Rails.logger.error("Razorpay Contact Creation Error: #{e.message}")
		  nil
		rescue StandardError => e
          Rails.logger.error("Unexpected Error: #{e.message}")
          nil
        end
    end

    def self.fund_account_creation(contact_id, bank_detail_id)
      bank_detail = BxBlockKnowyourcustomerkycverification2::BankDetail.find_by_id(bank_detail_id)
      if !bank_detail.blank?
		begin
		  fund_accunt_url = 'https://api.razorpay.com/v1/fund_accounts'
          params = {
					"contact_id": contact_id,
					"account_type": "bank_account",
					"bank_account": {
										"name": bank_detail.account_holder_name,
										"ifsc": bank_detail.ifsc_code,
										"account_number": bank_detail.account_number
					}
          }
          fund_account = BxBlockRazorpay::Razorpay.razorpay_api(fund_accunt_url, params)
          bank_detail.fund_account_id = fund_account["id"]
          bank_detail.save!
          fund_account
        rescue Razorpay::BadRequestError => e
          Rails.logger.error("Razorpay Fund Account Creation Error: #{e.message}")
		end
      end
    end

    def self.fund_account_validation(fund_account_id, amount, currency)
	   payout_url = 'https://api.razorpay.com/v1/fund_accounts/validations'
       params = {
           "account_number": ENV['RAZORPAY_BANK_ACCOUNT_NO'],
           "fund_account":
                {
                 "id": fund_account_id
                },
           "amount": amount,
           "currency": currency
       }
       fund_account = BxBlockRazorpay::Razorpay.razorpay_api(payout_url, params)
       fund_account
    end

    # def self.payout_creation(bank_detail_id, fund_account_id, amount, currency, mode, purpose)
	  #  bank_detail = BxBlockKnowyourcustomerkycverification2::BankDetail.find_by_id(bank_detail_id)
    #    if !bank_detail.blank?
    #      begin
    #        payout_url = 'https://api.razorpay.com/v1/payouts'
		#    params = {
		# 	  "account_number": ENV['RAZORPAY_BANK_ACCOUNT_NO'],
    #           "fund_account_id": fund_account_id,
    #           "amount": amount,
    #           "currency": currency,
    #           "mode": mode,
    #           "purpose": purpose,
    #           "queue_if_low_balance": true
    #           # "reference_id": "Acme Transaction ID 12345",
    #           # "narration": "Acme Corp Fund Transfer",
    #           # "notes": {
    #           #  "notes_key_1":"Tea, Earl Grey, Hot",
    #           #  "notes_key_2":"Tea, Earl Grey… decaf."
    #           #  }
		#     }
    #        payout = BxBlockRazorpay::Razorpay.razorpay_api(payout_url, params)
    #        payout
    #        # bank_detail.payout_id = payout["id"]
    #        # bank_detail.save!
    #      rescue Razorpay::BadRequestError => e
    #        Rails.logger.error("Razorpay Payout Creation Error: #{e.message}")
    #      end
    #     end
    # end

  end
end

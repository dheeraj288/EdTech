# frozen_string_literal: true

require 'httparty'

module BxBlockOrderManagement
  class PayoutService
  	include HTTParty
  	base_uri 'https://api.razorpay.com/v1'
  	
  	def initialize(order, account, payment)
      @order = order
      @account = account
      @amount = payment.amount
      @auth = {username: ENV['RAZORPAY_KEY'], password: ENV['RAZORPAY_SECRET']}
    end

    def process_payouts
      create_payouts
    end

    private

    def create_payouts
    	return if (@order.amount*100) != @amount
	    @order.order_items.group_by { |item| item.ebook.publisher }.each do |publisher_name, items|
	      total_amount = items.sum { |item| item.total_price } * 100 
	      commission_amount = items.sum {|item| item.total_price * item.ebook.commission_percentage.to_i/100}*100
	      publisher_amount = total_amount - commission_amount
	      publisher_account = AccountBlock::Account.find_by(publication_house_name: publisher_name)
	      bank_detail = BxBlockKnowyourcustomerkycverification2::BankDetail.where(user_id: publisher_account.id).first
	      fund_account_id = bank_detail.fund_account_id if bank_detail
	      next unless fund_account_id

	      payout_params = {
	        account_number: ENV['RAZORPAY_BANK_ACCOUNT_NO'], 
	        fund_account_id: fund_account_id,
	        amount: publisher_amount.to_i,
	        currency: 'INR',
	        mode: 'IMPS',
	        purpose: 'payout',
	        queue_if_low_balance: true,
	        reference_id: SecureRandom.uuid,
	        notes: {
					    order_id:@order.id,
					    publisher: publisher_account.id
					  }
	      }
	      self.class.post('/payouts', basic_auth: @auth, body: payout_params.to_json, headers: { 'Content-Type' => 'application/json' })
	    end
    end


  end
end

module BxBlockSplitpayments
  class SplitPaymentWorker
	  include Sidekiq::Worker
	  def perform(*args)
	    @orders =BxBlockOrderManagement::Order.where(status: "confirmed" ,payment_method: "online")
	    @orders.each do |order|
	      BxBlockSplitpayments::Order.complete_order(order)
	    end
	  end
	end
end
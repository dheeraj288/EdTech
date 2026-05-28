module BxBlockKnowyourcustomerkycverification2
	class PayuMerchantsController < ApplicationController
		# before_action :validate_json_web_token, :current_user
		
		def create
			payu_service = BxBlockKnowyourcustomerkycverification2::PayuService.new(ENV['PAYU_CLIENT_ID'], ENV['PAYU_CLIENT_SECRET'])
      access_token = payu_service.get_oauth_token
      if access_token
	      render json: { message: "toke fetched successfully", token: access_token }, status: :ok
	    else 
	      render json: {error: "error fetching token"}, status: :unprocessable_entity
	    end
		end
	end
end

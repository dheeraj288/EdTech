require 'net/http'
require 'uri'
require 'json'

module BxBlockKnowyourcustomerkycverification2
  class PayuService
    PAYU_BASE_URL = 'https://uat-accounts.payu.in'
    PAYU_MERCHANT_BASE_URL = 'https://uat-onepayuonboarding.payu.in'

    def initialize(client_id, client_secret)
      @client_id = client_id
      @client_secret = client_secret
    end

    def get_oauth_token
      uri = URI.parse("#{PAYU_BASE_URL}/oauth/token")
      request = Net::HTTP::Post.new(uri)
      request.set_form_data(
        'grant_type' => 'client_credentials',
        'client_id' => @client_id,
        'client_secret' => @client_secret,
        'scope' => "refer_child_merchant"
      )

     response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https') do |http|
      http.request(request)
     end

      if response.is_a?(Net::HTTPSuccess)
        data = JSON.parse(response.body)
        data['access_token']
      else
        raise "Error generating access token: #{response.body}"
      end
    end    
  end
end

	
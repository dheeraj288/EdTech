require "uri"
require "net/http"

module BxBlockRazorpay
  class Razorpay
  	class << self
  	  def razorpay_api(razorpay_url, param)
        send_razorpay_api(razorpay_url, param)
  	  end

  	  private
  	  def send_razorpay_api(razorpay_url, param)
  	  	url = URI(razorpay_url)
        https = Net::HTTP.new(url.host, url.port);
        https.use_ssl = true
        request = Net::HTTP::Post.new(url)
        # request["Authorization"] = authorization
        # request.basic_auth("rzp_test_sapKRVmuoSuL99", "MINaTvZlxiGqCBTbhgPMZV6z")
        request.basic_auth(ENV['RAZORPAY_KEY'], ENV['RAZORPAY_SECRET'])
        request_data = param
        request["Content-Type"] = "application/json"
        request.body = request_data.to_json
        response = https.request(request)
        JSON.parse(response.read_body)
  	  end

  	end
  end
end
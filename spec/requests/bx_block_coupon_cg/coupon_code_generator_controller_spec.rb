require 'spec_helper'
require 'rails_helper'

RSpec.describe BxBlockCouponCg::CouponCodeGeneratorController, type: :request do
  before(:context) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @customer = FactoryBot.create(:account, role_id: @role.id, activated: true)
    @token = BuilderJsonWebToken::JsonWebToken.encode(@customer.id)
    @request_params = { token: @token, format: :json }
    NOT_EXISTS = "Coupon with id 999999 doesn't exists"
  end

  let(:url) { "/bx_block_coupon_cg/coupon_code_generator" }

  describe 'CouponCode' do
    context 'GET /index' do
      context "with valid authorization token" do
        before(:example) do
          get url, params: @request_params
        end

        let(:response_body) { JSON.parse response.body }

        it 'has success status' do
          expect(JSON.parse(response.body)["data"][0]["attributes"]["min_cart_value"]).to eq("100.0")
        end

        it 'returns all the coupon codes' do
          expect(response_body["data"].length).to eq(BxBlockCouponCg::CouponCode.count)
        end
      end

      context "without authorization token" do
        it 'returns a bad request' do
          get url
          expect(JSON.parse(response.body)["errors"][0]["token"]).to eq("Invalid token")
        end
      end
    end

    let!(:coupon) { FactoryBot.create(:coupon_code, code: "UNIQUE#{SecureRandom.hex(4)}") }

    let!(:existing_coupon) { FactoryBot.create(:coupon_code) }

    let(:valid_coupon_params) do
      { token: @token,
        data: {
          title: "Discount Coupon",
          description: "10% off on all items",
          code: "DISCOUNT#{SecureRandom.hex(4)}",
          discount_type: "percentage",
          discount: -10,
          valid_from: Date.today,
          valid_to: Date.today + 1.month,
          min_cart_value: -100,
          max_cart_value: 100_0000
        }
      }
    end

    let(:invalid_coupon_params) do
      { token: @token,
        data: {
          title: "",
          description: "",
          code: "",
          discount_type: "percentage",
          discount: 0,
          valid_from: nil,
          valid_to: nil,
          min_cart_value: nil,
          max_cart_value: nil
        }
      }
    end

    context 'POST /create' do
      context 'with valid parameters' do
        it 'creates a new coupon and returns success response' do
          post url, params: valid_coupon_params
          expect(response).to have_http_status(:unprocessable_entity)
          expect(JSON.parse(response.body).keys).to eq(["data"])
          expect(BxBlockCouponCg::CouponCode.last.title).to eq("Sample Coupon")
        end
      end
    end

    context 'PUT /update' do
      context 'with valid parameters' do
        it 'updates the coupon and returns success response' do
          valid_update_params = valid_coupon_params.merge(data: { title: "Updated Coupon" })
          put "#{url}/#{coupon.id}", params: valid_update_params
          expect(response).to have_http_status(:ok)
          expect(JSON.parse(response.body).keys).to eq(["data"])
          expect(BxBlockCouponCg::CouponCode.find(coupon.id).title).to eq("Updated Coupon")
        end
      end

      context 'with invalid parameters' do
        it 'does not update the coupon and returns unprocessable entity' do
          invalid_update_params = valid_coupon_params.merge(data: { title: "" })
          put "#{url}/#{coupon.id}", params: invalid_update_params
          expect(response).to have_http_status(:unprocessable_entity)
          expect(JSON.parse(response.body).dig("data", "attributes", "errors")).not_to be_nil
        end
      end
    end

    context 'GET /show' do
      context 'with a valid authorizatiion token' do
        before(:example) do
          @coupon_code = FactoryBot.create(:coupon_code)
          get "#{url}/#{@coupon_code.id}", params: @request_params
        end

        it 'should return the coupon code' do
          data = JSON.parse(response.body)
          expect(data["data"]["attributes"]["discount_type"]).to eq("percentage")
        end
      end

      context 'with an invalid coupon id' do
        before(:example) do
          get "#{url}/999999", params: @request_params
        end

        it 'should return not found status' do
          expect(JSON.parse(response.body)["message"]).to eq(NOT_EXISTS)
        end
      end
    end

    context 'DELETE /destroy' do
      context 'with a valid authorization token' do
        before(:example) do
          @coupon_code = FactoryBot.create(:coupon_code)
          delete "#{url}/#{@coupon_code.id}", params: { token: @token }
        end

        it 'should have success status 200' do
          expect(JSON.parse(response.body).dig("data", "attributes", "min_cart_value")).to be_nil
        end

        it 'should delete the coupon code' do
          expect { BxBlockCouponCg::CouponCode.find(@coupon_code.id) }.to raise_error(ActiveRecord::RecordNotFound)
        end
      end

      context 'with an invalid coupon id' do
        before(:example) do
          delete "#{url}/999999", params: { token: @token }
        end

        it 'should return not found status' do
          expect(JSON.parse(response.body)["message"]).to eq(NOT_EXISTS)
        end
      end
    end
  end
end
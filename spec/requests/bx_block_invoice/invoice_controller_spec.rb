require 'rails_helper'

RSpec.describe BxBlockInvoice::InvoiceController, type: :controller do
  describe 'POST #create' do
  before do
    role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
    school = BxBlockCategories::School.create(email: FFaker::Internet.email, board: "UP Board", principal_name: "PP Singh", name: FFaker::Name.name, phone_number: "8785556565")
    @user = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true)
    @token = BuilderJsonWebToken.encode(@user.id)
  end
    let(:valid_params) do
      { token: @token,
        invoice: {
          order_id: 1,
          invoice_number: 'INV123',
          invoice_date: '2024-10-08',
          total_amount: 5000.0,
          company_address: '123 Company St',
          company_city: 'Cityville',
          company_zip_code: '12345',
          company_phone_number: '1234567890',
          bill_to_name: 'John Doe',
          bill_to_company_name: 'Doe Inc.',
          bill_to_address: '456 Client St',
          bill_to_city: 'Clienttown',
          bill_to_zip_code: '67890',
          bill_to_phone_number: '0987654321',
          bill_to_email: 'johndoe@example.com',
          item_name: 'Sample Item',
          item_unit_price: 100.0,
          payment_details: 'Paid in full',
          payment_method: 'Credit Card',
          razorpay_order_id: 'order_123abc'
        }
      }
    end

    let(:invalid_params) do
      { token: @token,
        invoice: {
          order_id: nil,  # Missing required field
          invoice_number: nil  # Missing required field
        }
      }
    end

    context 'when the request is valid' do
      it 'creates a new invoice' do
        post :create, params: valid_params
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body).keys).to eq(["invoice"])
      end
    end

    context 'when the request is invalid' do
      it 'does not create a new invoice and re-renders the new template' do
        post :create, params: invalid_params
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body).keys).to eq(["error"])
      end
    end
  end
end

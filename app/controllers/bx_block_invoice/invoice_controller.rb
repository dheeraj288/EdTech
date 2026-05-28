module BxBlockInvoice
  class InvoiceController < BxBlockInvoice::ApplicationController
    def create
        @invoice = Invoice.new(invoice_params)

        if @invoice.save
           render json: {
            invoice:@invoice
          }
        else
          render json: {
            error:"invoice is not created"
          }
        end
    end

    private

     def invoice_params
         params.require(:invoice).permit(
           :order_id, :invoice_number, :invoice_date, :total_amount, 
           :company_address, :company_city, :company_zip_code, :company_phone_number, 
           :bill_to_name, :bill_to_company_name, :bill_to_address, :bill_to_city, 
           :bill_to_zip_code, :bill_to_phone_number, :bill_to_email, :item_name, 
           :item_unit_price, :payment_details, :payment_method, :razorpay_order_id
         )
     end
  end
end

class AddPaymentDetailsToInvoice < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_invoice_invoices, :payment_details, :text
    add_column :bx_block_invoice_invoices, :payment_method, :string
    add_column :bx_block_invoice_invoices, :razorpay_order_id, :string
  end
end

module BxBlockInvoice
  class Invoice < ApplicationRecord
    self.table_name = :bx_block_invoice_invoices
    belongs_to :order, class_name: "BxBlockInvoice::Order", optional: true
    has_many :invoice_items, class_name: "BxBlockInvoice::InvoiceItem", foreign_key: :invoice_id
    validates_presence_of :item_name

  end
end


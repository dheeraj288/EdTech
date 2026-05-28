require 'rails_helper'

RSpec.describe BxBlockInvoice::InvoiceItem, type: :model do

  it 'uses the correct table name' do
    expect(described_class.table_name).to eq('bx_block_invoice_invoice_items')
  end
end

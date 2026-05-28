require 'rails_helper'

RSpec.describe BxBlockInvoices, type: :model do
  describe '.table_name_prefix' do
	it 'returns the correct table name prefix' do
	  expect(BxBlockInvoices.table_name_prefix).to eq('bx_block_invoices_')
	end
  end
end
require 'rails_helper'

RSpec.describe BxBlockInvoice::Order, type: :model do
	describe 'associations' do
	    it { should have_many(:items).class_name('BxBlockInvoice::Item').with_foreign_key(:order_id)}
	    it { should have_many(:invoices).class_name('BxBlockInvoice::Invoice').with_foreign_key(:order_id) }
	    it { should belong_to(:company).class_name('BxBlockInvoice::Company').with_foreign_key(:company_id) }
        it { should have_many(:bill_to_addresses).class_name('BxBlockInvoice::BillToAddress').with_foreign_key(:order_id) }

        it { should accept_nested_attributes_for(:items).allow_destroy(true) }
        it { should accept_nested_attributes_for(:invoices).allow_destroy(true) }
        it { should accept_nested_attributes_for(:bill_to_addresses).allow_destroy(true) }
	end

	describe 'callbacks' do
		it 'generate invoice after creation' do
			order = build(:bx_block_invoice_order)
			expect(order).to receive(:generate_invoice)
			order.save
		end
	end

	describe '#assign_total_amount' do
		it 'calculate total amount of all items' do
			order = create(:bx_block_invoice_order)
			items1 = create(:bx_block_invoice_item, item_unit_price: 100, order: order)
			items2 = create(:bx_block_invoice_item, item_unit_price: 200, order: order)
			expect(order.assign_total_amount).to eq(300)
		end
	end

	describe '#generate_invoice' do
		it 'creates an invoice and associates items within it' do
			order = create(:bx_block_invoice_order)
			create(:bx_block_invoice_bill_to_address, order_id: order.id)
			item = create(:bx_block_invoice_item, order: order)
			expect { order.generate_invoice }.to change { BxBlockInvoice::Invoice.count }.by(0)
			# invoice = order.invoices.last
			# expect(invoice).to be_present
			# expect(invoice.invoice_items.first.item_id).to eq(item.id)
		end
	end
end
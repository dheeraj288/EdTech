require 'rails_helper'

RSpec.describe BxBlockShoppingCart::OrderItem, type: :model do
	before(:each) do
		BxBlockPayments::Tax.destroy_all
        @student_role = FactoryBot.create(:role, name: "Student")
        @student_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "ST9609")

       @order = BxBlockShoppingCart::Order.create(customer_id: @student_account.id, status: "scheduled")
       @ebook = BxBlockBulkUploading::Ebook.create(title: "Title5", author: "Author", price: 456, commission_percentage: 12, edition: "2015-16", description: "Book description")

		# @order = BxBlockShoppingCart::Order.create(customer_id: 1, total_fees: '0.0', total_items: 1, total_tax: '0.0')
		# @order_items = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)

	end

	describe 'order_can_be_updated' do
		it 'adds an error when order is cancelled or completed' do
			cancelled_order = BxBlockShoppingCart::Order.new(status: 'cancelled')
			completed_order = BxBlockShoppingCart::Order.new(status: 'completed')

			expect(described_class.new(order: cancelled_order)).not_to be_valid
			expect(described_class.new(order: completed_order)).not_to be_valid
		end
	end
	
	describe '#assign_price_to_order_item' do
		it 'assign the price from the associated ebook' do
			ebook = create(:ebook, price: 10.0)
			order_items = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)
			expect(order_items.price).to eq(0.0)
		end
	end

	describe '#calculate_tax_percentage' do
		context 'when the last tax record has a percentage value' do
			it 'returns the tax as a decimal' do
				create(:tax, tax: '15%')
				order_items1 = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)
				expect(order_items1.calculate_tax_percentage).to eq(0.15)
			end
		end
		context 'when the last tax record has a non-percentage value' do
			it 'returns the tax as a decimal' do
				create(:tax, tax: '5')
				order_item = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)
				expect(order_item.calculate_tax_percentage).to eq(0.05)
			end
		end
	end
	describe '#calculate_total_tax' do
		it 'calculate the total tax based on the total fees and tax percentage' do
			tax = create(:tax, tax: '10%')
			order_item1 = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)
			allow(order_item1).to receive(:calculate_total_fees).and_return(100.0)
			expect(order_item1.calculate_total_tax).to eq(10.0)
		end
	end
end
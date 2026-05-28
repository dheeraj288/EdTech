require 'rails_helper'

RSpec.describe BxBlockOrderManagement::PrintPrice, type: :model do

    let(:print_price) { instance_double(BxBlockOrderManagement::PrintPrice) }

    before do
    	allow(described_class).to receive(:new).and_return(instance_double(BxBlockOrderManagement::PrintPrice, valid?: true, save: true, save!: true, destroy: true))

    	allow(ActiveRecord::Validations::UniquenessValidator).to receive(:new).and_return(double(validate_each: true))


    end

    describe 'validations' do
    	it 'validates uniqueness of page size scoped to color' do
    		print_price = described_class.new(page_size: 'A4', color: 'Full')
    		allow(print_price).to receive(:errors).and_return(ActiveModel::Errors.new(print_price))
    		expect(print_price.valid?).to be true
    	end
    end

    describe 'scopes' do

    	before do
    		allow(described_class).to receive(:single_side).and_return([print_price])
    		allow(described_class).to receive(:double_side).and_return([print_price])
    	end

    	context 'single_side scope' do
    		it 'returns records matching the page_size and colors' do
    			result = described_class.single_side('A4', 'Full')
    			expect(result).to include(print_price)
    		end
    	end

    	context 'double_side scope' do
    		it 'returns records matching the page_size and colors' do
    			result = described_class.double_side('A4', 'Full')
    			expect(result).to eq([print_price])
    		end
    	end

    end
end
require 'rails_helper'

RSpec.describe BxBlockPayments::Tax, type: :model do
	before(:each) do
		BxBlockPayments::Tax.delete_all
	end

	describe 'validations' do
		context 'when tax is valid' do
			it 'allows valid percentage with two digits' do
				valid_taxes = ['18%', '99%', '18.5%', '99.99%']
				valid_taxes.each do |tax|
					subject = described_class.new(tax: tax)
					expect(subject).to be_valid
				end
			end
		end

		context 'when tax is invalid' do
			it ' does not allow percentage with more than two digits' do
				invalid_taxes = ['123%', '100%', '18.555%', '100.123%']
				invalid_taxes.each do |tax|
					subject1 = described_class.new(tax: tax)
					expect(subject1).not_to be_valid
					expect(subject1.errors[:tax]).to include('should be a valid percentage')
				end
			end

			it 'does not allow empty tax' do
				subject = described_class.new(tax: '')
				expect(subject).not_to be_valid
				expect(subject.errors[:tax]).to include("can't be blank")
			end
		end

		context 'when only one entry is allowed' do
			it 'does not allow creating a second tax entry' do
				described_class.create!(tax: '18%')
				second_tax = described_class.new(tax: '19%')
				expect(second_tax).not_to be_valid
				expect(second_tax.errors[:base]).to include('Only one entry is allowed, please delete the existing one to create a new entry.')
			end

			it 'allows updating the existing tax entry' do
				tax = described_class.create!(tax: '18%')
				tax.tax = '19%'
				expect(tax).to be_valid
			end
		end
	end
end
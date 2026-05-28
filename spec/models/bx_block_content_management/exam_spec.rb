require 'rails_helper'

RSpec.describe BxBlockContentManagement::Exam, type: :model do
	subject { BxBlockContentManagement::Exam.new(heading: 'Final Exam', to: Date.today + 1, from: Date.today ) }

	it 'is valid with valid attributes' do
		expect(subject).to be_valid
	end

	it 'is invalid without a heading' do
		subject.heading = nil
		expect(subject).not_to be_valid
	end

	it 'is invalid without a from date' do
		subject.from = nil
		expect(subject).not_to be_valid
	end

	it 'is invalid without a to date' do
		subject.to = nil
		expect(subject).not_to be_valid
	end

	it 'is invalid if the to date is before the from date' do
		subject.to = Date.today - 1
		expect(subject).not_to be_valid
	end

	it 'returns the heading as name' do
		expect(subject.name).to eq('Final Exam')
	end
end
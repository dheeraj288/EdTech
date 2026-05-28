require 'rails_helper'

RSpec.describe 'BxBlockContentManagement::Audio', type: :model do

	describe 'validations' do
		let(:audio) { build(:audio) }

		it 'is valid with an audio file and attached item' do
			expect(audio).to be_valid
		end

		it 'is invalid without an audio file' do
			audio.audio = nil
			expect(audio).not_to be_valid
		end

		it 'is invalid without an attached item' do
			audio.attached_item = nil
			expect(audio).not_to be_valid
		end
	end
end
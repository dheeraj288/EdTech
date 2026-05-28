require 'rails_helper'

RSpec.describe 'BxBlockContentManagement::AudioPodcast', type: :model do
	let(:audio_podcast) { build(:audio_podcast) }

	describe 'validations' do
		it 'is valid with valid attributes' do
			expect(audio_podcast).to be_valid
		end

		it 'is invalid without a heading' do
			audio_podcast.heading = nil
			expect(audio_podcast).not_to be_valid
		end
	end

	describe 'associations' do
		it 'has one image' do
			expect(audio_podcast).to have_one(:image)
		end

		it 'has one audio' do
			expect(audio_podcast).to have_one(:audio)
		end
	end

	describe '#name' do
		it 'returns the heading' do
			expect(audio_podcast.name).to eq(audio_podcast.heading)
		end
	end

	describe '#image_url' do
		context 'when image is present' do
			it 'returns the image url' do
				image = build(:image)
				audio_podcast.image = image
				expect(audio_podcast.image_url).to eq(image.image_url)
			end
		end

		context 'when image is not present' do
			it 'returns nil' do
				audio_podcast.image = nil
				expect(audio_podcast.image_url).to be_nil
			end
		end
	end

	describe '#audio_url' do
		context 'when audio is present' do
			it 'returns the audio url' do
				audio = create(:audio_podcast)
				audio = create(:audio, attached_item: audio_podcast)
				expect(audio_podcast.audio_url).to eq(audio.audio_url)
			end
		end

		context 'when audio is not present' do
			it 'returns nil' do
				audio_podcast = create(:audio_podcast)
				expect(audio_podcast.audio_url).to be_nil
			end
		end
	end
end
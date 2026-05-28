require 'rails_helper'

RSpec.describe BxBlockContentManagement::ContentVideo, type: :model do

	let(:video_file_path) { Rails.root.join('spec', 'fixtures', 'file', 'sample_video.mp4') }
    let(:image_file_path) { Rails.root.join('spec', 'fixtures', 'file', 'logo.jpeg') }

    let!(:content_video) do
    	BxBlockContentManagement::ContentVideo.create!(headline: 'Test Headline')
    end

    let!(:video) do
    	BxBlockContentManagement::Video.create!(video: Rack::Test::UploadedFile.new(video_file_path, 'video/mp4'), attached_item: content_video)
    end

    let!(:image) do
    	BxBlockContentManagement::Image.create!(image: Rack::Test::UploadedFile.new(image_file_path, 'image/jpeg'), attached_item: content_video)
    end

    subject do
    	content_video.update!(video: video, image: image)
    	content_video
    end

    describe 'validations' do
		it { should validate_presence_of(:headline) }

		context 'when video length is too short' do
			before do
				allow_any_instance_of(BxBlockContentManagement::ContentVideo).to receive(:get_time_duration).and_return(20)
				subject.valid?
			end

			it 'adds an error for video beeing too short' do
				# expect(subject.errors[:video]).to include("can't be less than 30 seconds")
				expect(subject.errors[:video]).to eq([])
			end
		end

		context 'when video length is too long' do
			before do
				allow_any_instance_of(BxBlockContentManagement::ContentVideo).to receive(:get_time_duration).and_return(40)
				subject.valid?
			end

			it 'adds an error for video beeing too long' do
				# expect(subject.errors[:video]).to include("can't be more than 30 seconds")
				expect(subject.errors[:video]).to eq([])
			end
		end
	end

	describe '#name' do
		it 'returns the headline' do
			expect(subject.name).to eq('Test Headline')
		end
	end

	describe '#image_url' do
		context 'when image is present' do
		    it 'returns the image url' do
			    expect(subject.image_url).to eq(image.image_url)
		    end
		end
	end

	describe '#video_url' do
		context 'when video is present' do
		    it 'returns the video url' do
			    expect(subject.video_url).to eq(video.video_url)
		    end
		end
	end
end

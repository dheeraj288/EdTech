require 'rails_helper'

RSpec.describe BxBlockDownload::Downloadable, type: :model do
  let(:downloadable) { BxBlockDownload::Downloadable.new(reference_id: 1, reference_type: 'BxBlockReference') }
  CAN_NOT_BE_BLANK = "can't be blank"
  FILE = 'logo.pdf'
  describe 'validations' do
    context 'when files are attached' do
      it 'can have multiple files attached' do
        downloadable.files.attach(
          io: File.open(Rails.root.join('spec', 'fixtures', 'file',FILE)),
          filename: FILE,
          content_type: 'application/pdf'
        )
        expect(downloadable.save).to be_truthy
        expect(downloadable.files.count).to eq(1)
      end
    end

    context 'when no files are attached' do
      it 'is not validd' do
        expect(downloadable.valid?).to be_falsey
        expect(downloadable.errors[:files]).to include(CAN_NOT_BE_BLANK)
      end
    end

    context 'when only reference_id is missing' do
      it 'is not a valid' do
        downloadable.reference_id = nil
        expect(downloadable.valid?).to be_falsey
        expect(downloadable.errors[:reference_id]).to include(CAN_NOT_BE_BLANK)
      end
    end

    context 'when only reference_type is missing' do
      it 'is not Binding ' do
        downloadable.reference_type = nil
        expect(downloadable.valid?).to be_falsey
        expect(downloadable.errors[:reference_type]).to include(CAN_NOT_BE_BLANK)
      end
    end
  end
end

require 'rails_helper'

RSpec.describe BxBlockContentManagement::ErrorTracker, type: :model do
  let(:error_tracker) { described_class.new }

  describe '#initialize' do
    it 'initializes with an empty errors array' do
      expect(error_tracker.get_errors).to be_empty
    end
  end

  describe '#add_errors' do
    it 'adds errors to the errors array' do
      error_tracker.add_errors(['Error 1', 'Error 2'])
      expect(error_tracker.get_errors).to contain_exactly('Error 1', 'Error 2')
    end
  end

  describe '#error?' do
    context 'when there are no errors' do
      it 'returns false' do
        expect(error_tracker.error?).to be_falsey
      end
    end
context 'when there are errors' do
  it 'returns true' do
    error_tracker.add_errors(['Error 1'])
    expect(error_tracker.error?).to be_truthy
  end
end

  end

  describe '#success?' do
    context 'when there are no errors' do
      it 'returns true' do
        expect(error_tracker.success?).to be_truthy
      end
    end
context 'when there are errors' do
  it 'returns false' do
    error_tracker.add_errors(['Error 1'])
    expect(error_tracker.success?).to be_falsey
  end
end

  end

  describe '#get_errors' do
    it 'returns the list of errors' do
      errors = ['Error 1', 'Error 2']
      error_tracker.add_errors(errors)
      expect(error_tracker.get_errors).to eq(errors)
    end
  end
end
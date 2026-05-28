require 'rails_helper'
RSpec.describe BxBlockBulkUploading::Attachment, type: :model do
  describe 'dependency' do
	it { should belong_to(:account) }
  end
end
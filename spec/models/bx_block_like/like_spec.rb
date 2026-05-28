require 'rails_helper'

RSpec.describe BxBlockLike::Like, type: :model do
  describe 'associations' do
    it { should belong_to(:likeable) }
  end
end

require 'rails_helper'

RSpec.describe BxBlockProfileBio::Achievement, type: :model do
  describe 'associations' do
    it { should belong_to(:profile_bio) }
  end
end

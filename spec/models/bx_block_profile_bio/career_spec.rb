require 'rails_helper'

RSpec.describe BxBlockProfileBio::Career, type: :model do
  describe 'associations' do
    it { should belong_to(:profile_bio) }
  end

  describe 'enums' do
    it { should define_enum_for(:sector).with_values([:Government, :Private]).with_prefix(:sector) }
  end
end

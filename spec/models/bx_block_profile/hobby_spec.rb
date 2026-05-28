require 'rails_helper'

RSpec.describe BxBlockProfile::Hobby, type: :model do
  describe 'associations' do
    it { should belong_to(:profile).class_name('BxBlockProfile::Profile') }
  end

  describe 'validations' do
    it { should validate_presence_of(:profile_id) }
  end
end

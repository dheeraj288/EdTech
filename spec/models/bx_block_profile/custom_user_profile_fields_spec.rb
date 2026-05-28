require 'rails_helper'

RSpec.describe BxBlockProfile::CustomUserProfileFields, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
    it { should validate_presence_of(:field_type) }
  end
end

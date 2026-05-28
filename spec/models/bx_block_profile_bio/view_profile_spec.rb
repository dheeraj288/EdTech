require 'rails_helper'

RSpec.describe BxBlockProfileBio::ViewProfile, type: :model do
  describe 'associations' do
    it { should belong_to(:viewer).class_name('AccountBlock::Account').with_foreign_key('view_by_id').optional }
    it { should belong_to(:profile_bio).class_name('BxBlockProfileBio::ProfileBio').with_foreign_key('profile_bio_id').optional }
  end
end

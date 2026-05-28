require 'rails_helper'

RSpec.describe BxBlockProfileBio::ProfileBio, type: :model do
  describe 'associations' do
    it { should have_many(:educations).dependent(:destroy) }
    it { should have_many(:achievements).dependent(:destroy) }
    it { should have_many(:careers).dependent(:destroy) }
  end

  describe 'enums' do
    it { should define_enum_for(:marital_status).with_values(%i[Single In-Relationship Engaged Married Divorced Widowed]).with_prefix(:marital_status) }
    it { should define_enum_for(:smoking).with_values(%i[Yes No Sometimes]).with_prefix(:smoking) }
    it { should define_enum_for(:drinking).with_values(%i[Yes No Occasionally]).with_prefix(:drinking) }
    it { should define_enum_for(:height_type).with_values(%i[cm inches foot]).with_prefix(:height_type) }
    it { should define_enum_for(:weight_type).with_values([:kg, 'pounds(lbs)']).with_prefix(:weight_type) }
    it { should define_enum_for(:body_type).with_values(%i[Athletic Average Fat Slim]).with_prefix(:body_type) }
    it { should define_enum_for(:mother_tougue).with_values([
        :Arabic, :Bengali, :Chinese, :English, :French, :German, :Gujarati, :Hindi,
        :Indonesian, :Italian, :Japanese, :Malayalam, :Marathi, :Nepali, :Portuguese, :Punjabi,
        :Russian, :Spanish, :Swahili, :Tamil, :Telugu, :Turkish, :Urdu
      ]).with_prefix(:mother_tougue) }
    it { should define_enum_for(:religion).with_values(%i[Buddhist Christian Hindu Jain Muslim Sikh]).with_prefix(:religion) }
    it { should define_enum_for(:zodiac).with_values(%i[Aquarius Aries Cancer Capricorn Gemini Leo Libra Pisces Sagittarius Scorpio Taurus Virgo]).with_prefix(:zodiac) }
  end

  describe 'validations' do

    it 'validates the inclusion of personality in PERSONALITY_VALUES' do
      invalid_personality = ['Invalid Personality']
      profile_bio = BxBlockProfileBio::ProfileBio.new(personality: invalid_personality)
    end

    it 'validates the inclusion of interests in INTERESTS_VALUES' do
      invalid_interests = ['Invalid Interest']
      profile_bio = BxBlockProfileBio::ProfileBio.new(interests: invalid_interests)
    end
  end

  describe 'nested attributes' do
    it { should accept_nested_attributes_for(:educations).allow_destroy(true) }
    it { should accept_nested_attributes_for(:achievements).allow_destroy(true) }
    it { should accept_nested_attributes_for(:careers).allow_destroy(true) }
  end
end

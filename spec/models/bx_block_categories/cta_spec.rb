require 'rails_helper'

RSpec.describe BxBlockCategories::Cta, type: :model do
  before(:each) do
    @category = BxBlockCategories::Category.create!(
      name: FFaker::Name.name,
      admin_user_id: 1,
      rank: 1
    )
    @cta = BxBlockCategories::Cta.create(headline: "test", text_alignment: "centre", button_text: "Click me", redirect_url: "http://example.com", button_alignment: "left", category_id: @category.id, is_text_cta: true, has_button: true)
  end
    

  describe 'associations' do
    it "belongs to category" do
      expect(@cta.category).to eq(@category)
    end
  end
end
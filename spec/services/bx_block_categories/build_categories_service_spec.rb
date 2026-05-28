require 'rails_helper'

RSpec.describe BxBlockCategories::BuildCategories, type: :service do
  describe '.call' do
    let(:categories_and_sub_categories) do
      {
        "K12" => [
          "Pre Primary (kg)",
          "Primary (1 to 5)"
        ],
        "Higher Education" => [
          "Engineering",
          "Medicine & Health Sciences"
        ]
      }
    end
    before do
      BxBlockCategories::BuildCategories.call(categories_and_sub_categories)
    end

    it 'creates categories with the correct names' do
      expect(BxBlockCategories::Category.find_by(name: 'K12')).to be_present
      expect(BxBlockCategories::Category.find_by(name: 'Higher Education')).to be_present
    end

    it 'creates subcategories under the correct category' do
      k12 = BxBlockCategories::Category.find_by(name: 'K12')
      higher_education = BxBlockCategories::Category.find_by("name ilike '%higher education%'")

      expect(k12.sub_categories.find_by(name: 'Pre Primary (kg)')).to be_present
      expect(k12.sub_categories.find_by(name: 'Primary (1 to 5)')).to be_present
      expect(higher_education.sub_categories.find_by(name: 'Engineering')).to be_present
      expect(higher_education.sub_categories.find_by(name: 'Medicine & Health Sciences')).to be_present
    end

    it 'assigns the correct identifier to the categories' do
      k12 = BxBlockCategories::Category.find_by(name: 'K12')
      higher_education = BxBlockCategories::Category.find_by("name ilike '%higher education%'")

      expect(k12.identifier).to eq('k12')
      expect(higher_education.identifier).to eq('higher_education')
    end

    it 'does not create duplicate categories' do
      expect { BxBlockCategories::BuildCategories.call(categories_and_sub_categories) }
        .not_to change { BxBlockCategories::Category.count }
    end

    it 'does not create duplicate subcategories' do
      k12 = BxBlockCategories::Category.find_by(name: 'K12')

      expect { BxBlockCategories::BuildCategories.call(categories_and_sub_categories) }
        .not_to change { k12.sub_categories.count }
    end
  end
end
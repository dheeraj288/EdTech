require 'rails_helper'

RSpec.describe BxBlockCatalogue::Catalogue, type: :model do
  describe 'associations' do
    it { should belong_to(:category).class_name('BxBlockCategories::Category').with_foreign_key('category_id') }
    it { should belong_to(:sub_category).class_name('BxBlockCategories::SubCategory').with_foreign_key('sub_category_id') }
    it { should belong_to(:brand).optional }
    it { should have_many(:reviews).dependent(:destroy) }
    it { should have_many(:catalogue_variants).dependent(:destroy) }
  end

  describe 'enums' do
    it { should define_enum_for(:availability).with_values([:in_stock, :out_of_stock]) }
  end

  describe '#average_rating' do
    let(:catalogue) { described_class.new }

    context 'when there are no reviews' do
      it 'returns 0' do
        expect(catalogue.average_rating).to eq(0)
      end
    end

    context 'when there are reviews' do
      before do
        catalogue.reviews.build(rating: 3)
        catalogue.reviews.build(rating: 5)
      end

      it 'returns the average rating' do
        expect(catalogue.average_rating).to eq(4.0)
      end
    end
  end
end

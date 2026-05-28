require 'rails_helper'

RSpec.describe BxBlockFavourites::Favourite, type: :model do
  describe 'Database' do
    it 'should have the correct table name' do
      expect(described_class.table_name).to eq('favourites')
    end
  end
end


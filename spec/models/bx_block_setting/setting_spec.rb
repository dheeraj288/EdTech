require 'rails_helper'

RSpec.describe BxBlockSettings::Setting, type: :model do
  describe 'Database columns' do
    it { should have_db_column(:id).of_type(:integer) }
    it { should have_db_column(:title).of_type(:string) }
    it { should have_db_column(:name).of_type(:string) }
  end
end

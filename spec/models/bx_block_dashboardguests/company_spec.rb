require 'rails_helper'

RSpec.describe BxBlockDashboardguests::Company, type: :model do
  # describe 'Associations' do
  #   it { should have_one_attached(:doc).dependent(:destroy) }
  # end

  describe 'Validations' do
    it { should validate_presence_of(:company_name) }
  end

  describe 'Database Columns' do
    it { should have_db_column(:company_name).of_type(:string) }
  end
end

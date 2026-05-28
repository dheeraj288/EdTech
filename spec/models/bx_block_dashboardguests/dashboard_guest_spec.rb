require 'rails_helper'

RSpec.describe BxBlockDashboardguests::DashboardGuest, type: :model do
  describe 'Associations' do
    it { should belong_to(:company).class_name('BxBlockDashboardguests::Company') }
  end

  describe 'Validations' do
    it { should validate_presence_of(:invest_amount) }
    it { should validate_presence_of(:date_of_invest) }
  end
end

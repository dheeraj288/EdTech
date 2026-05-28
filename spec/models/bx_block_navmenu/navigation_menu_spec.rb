require 'rails_helper'

RSpec.describe BxBlockNavmenu::NavigationMenu, type: :model do
  subject { described_class.new }

  describe 'basic instantiation' do
    it 'can be instantiated' do
      expect(subject).to be_an_instance_of(BxBlockNavmenu::NavigationMenu)
    end

    it 'responds to attributes' do
      expect(subject).to respond_to(:created_at)
      expect(subject).to respond_to(:updated_at)
    end
  end
end
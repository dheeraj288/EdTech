require 'rails_helper'

RSpec.describe BxBlockNavmenu::Create, type: :service do
  let(:attributes) do
    {
      'top' => ['Home', 'About Us'],
      'footer' => ['Contact', 'Privacy Policy']
    }
  end

  subject { described_class.new(attributes) }

  describe '#execute' do
    it 'creates or updates the navigation menus' do
      expect { subject.execute }.to change(BxBlockNavmenu::NavigationMenu, :count).by(2)

      top_menu = BxBlockNavmenu::NavigationMenu.find_by(position: 'top')
      footer_menu = BxBlockNavmenu::NavigationMenu.find_by(position: 'footer')

      expect(top_menu.items).to eq(['Home', 'About Us'])
      expect(footer_menu.items).to eq(['Contact', 'Privacy Policy'])
    end

    it 'returns all navigation menus' do
      subject.execute
      expect(subject.execute).to match_array(BxBlockNavmenu::NavigationMenu.all)
    end

    it 'runs inside a transaction' do
      expect(ActiveRecord::Base).to receive(:transaction).at_least(:once).and_call_original
      subject.execute
    end

    context 'when an error occurs' do
      it 'raises an exception and rolls back the transaction' do
        allow_any_instance_of(BxBlockNavmenu::NavigationMenu).to receive(:save!).and_raise(ActiveRecord::RecordInvalid)

        expect { subject.execute }.to raise_error(ActiveRecord::RecordInvalid)
        expect(BxBlockNavmenu::NavigationMenu.count).to eq(0)
      end
    end
  end
end
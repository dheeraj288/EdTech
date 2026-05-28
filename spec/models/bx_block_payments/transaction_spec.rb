require 'rails_helper'

RSpec.describe BxBlockPayments::Transaction, type: :model do
  let(:account) { AccountBlock::Account.create(email: 'test@example.com', password: 'password') }

  subject { described_class.new(status: :success, account: account) }

  describe 'associations' do
    it 'belongs to account' do
      association = described_class.reflect_on_association(:account)
      expect(association.macro).to eq(:belongs_to)
      expect(association.class_name).to eq('AccountBlock::Account')
    end
  end

  describe 'enums' do
    it 'defines status enum' do
      expect(described_class.statuses).to include('failed' => 0, 'success' => 1)
    end
  end
end

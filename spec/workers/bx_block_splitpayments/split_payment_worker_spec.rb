require 'rails_helper'

RSpec.describe BxBlockSplitpayments::SplitPaymentWorker, type: :worker do
    @student_role = FactoryBot.create(:role, name: "Student")
    @student_account = FactoryBot.create(:account, role_id: @student_role.id)
    @order =  BxBlockOrderManagement::Order.create(account_id: @student_account.id, status: "created")
  @completed_order = FactoryBot.create(:order, account_id: @student_account.id, status: "confirmed", payment_method: "online", is_gift: false) 
  @another_completed_order = FactoryBot.create(:order, account_id: @student_account.id, status: "confirmed", payment_method: "online", is_gift: false) 
  @non_completed_order =  FactoryBot.create(:order, account_id: @student_account.id,status: "payment_pending", payment_method: "online", is_gift: false) 
  @split_order = FactoryBot.create(:order, account_id: @student_account.id,status: "confirmed", payment_method: "online", is_gift: true) 
  @offline_order = FactoryBot.create(:order, account_id: @student_account.id,status: "confirmed", payment_method: "offline", is_gift: false) 

  before do
    # Clear any existing order complete methods to avoid interference with expectations
    allow(BxBlockSplitpayments::Order).to receive(:complete_order)
  end


  describe '#perform' do
    it 'does not complete non-completed orders' do
      expect(BxBlockSplitpayments::Order).not_to receive(:complete_order).with(@non_completed_order)

      BxBlockSplitpayments::SplitPaymentWorker.new.perform
    end

    it 'does not complete split orders' do
      expect(BxBlockSplitpayments::Order).not_to receive(:complete_order).with(@split_order)

      BxBlockSplitpayments::SplitPaymentWorker.new.perform
    end

    it 'does not complete offline orders' do
      expect(BxBlockSplitpayments::Order).not_to receive(:complete_order).with(@offline_order)

      BxBlockSplitpayments::SplitPaymentWorker.new.perform
    end
  end
end

require 'rails_helper'

RSpec.describe BxBlockInvoice::Item, type: :model do
  it { should belong_to(:order).class_name('BxBlockInvoice::Order').optional }
end

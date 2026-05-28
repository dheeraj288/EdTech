require 'rails_helper'

RSpec.describe BxBlockKnowyourcustomerkycverification2::Onfido, type: :model do
	describe 'enums' do
		it { should define_enum_for(:kyc_status).with_values([:pending, :submitted, :verified, :rejected]) }
	end
end
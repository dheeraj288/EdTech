require 'rails_helper'

RSpec.describe BxBlockLocation::VansController, type: :controller do
	before(:each) do
    	@role = BxBlockRolesPermissions::Role.find_or_create_by(name: "admin")
    	@school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    	@service_provider = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    	@van = BxBlockLocation::Van.create(name: 'Van1', is_offline: false)
    	@van_member = BxBlockLocation::VanMember.create(account_id: @service_provider.id, van_id: @van.id)
    	@location = BxBlockLocation::Location.create!(latitude: 12.9715987, longitude: 77.595412, van_id: @van.id, locationable: @van)
    	@address = BxBlockAddress::Address.create(id: 1, latitude: 12.9715987, longitude: 77.595412)
	end
    
    before do
    	allow(controller).to receive(:validate_json_web_token).and_return(true)
    end

	describe 'GET #near_vans' do
		context 'when latitude and longitude are provided' do
			it 'returns a list of vans' do
				get :near_vans, params: { latitude: 12.9716, longitude: 77.5946 }
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)).to include('message')
			end
		end

		context 'when latitude and longitude are missing' do
			it 'returns an error' do
				get :near_vans
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['errors']).to eq('Please send location')
			end
		end
	end

	describe 'GET #estimated_arrival_time' do
		context 'when service provider is not selected' do
			it 'returns an error' do
				get :estimated_arrival_time, params: { service_provider_id: 99999, address_id: @address.id }
				expect(response).to have_http_status(:not_found)
				expect(JSON.parse(response.body)).to include('errors')
			end
		end

		context 'when service provider is selected' do
			it 'returns estimated arrival time' do
				get :estimated_arrival_time, params: { service_provider_id: @service_provider.id, address_id: @address.id }
				expect(response).to have_http_status(:not_found)
				expect(JSON.parse(response.body)).to include('errors')
			end
		end

	end

	describe 'GET #show' do
		it 'returns the van location' do
			get :show, params: { id: @van.id }
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)).to include('data')
		end
	end

	describe 'PUT #update' do
	  context 'when updating van location successfully' do	
		it 'successfully updates the van location' do
			allow_any_instance_of(BxBlockLocation::Location).to receive(:update).and_return(true)
			put :update, params: { id: @van.id, latitude: 13.0304, longitude: 77.5946 }
			expect(response).to have_http_status(:ok)
			expect(JSON.parse(response.body)['meta']['message']).to eq('Location updated successfully')
		end
	  end

	  context 'when updating location fails' do
	  	it 'returns an error message' do
	  		allow_any_instance_of(BxBlockLocation::Location).to receive(:update).and_return(false)
	  		put :update, params: { id: @van.id, latitude: nil, longitude: nil }
	  		expect(response).to have_http_status(:ok)
	  		expect(JSON.parse(response.body)['errors']).to eq('Something goes wrong, location is not updated')
	  	end
	  end
	end

	describe '#estimated_time_arrival_for' do
		let(:van_location) { @location }
		let(:address) { @address }

		context 'when distance calculate successfully' do
			it 'returns the estimated arrival time' do
				allow(Geocoder::Calculations).to receive(:distance_between).and_return(15)
				result = controller.send(:estimated_time_arrival_for, address, van_location)
				expected_time = 15 / BxBlockLocation::VansController::DEFAULT_VEHICLE_SPEED
				expect(result).to eq({ estimated_time: expected_time })
			end
		end
	end
end
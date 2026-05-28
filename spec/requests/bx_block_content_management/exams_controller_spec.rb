require 'rails_helper'

RSpec.describe BxBlockContentManagement::ExamsController, type: :controller do
	let!(:exam1) { BxBlockContentManagement::Exam.create(heading: 'First Exam', to: Date.today + 1, from: Date.today ) }
	let!(:exam2) { BxBlockContentManagement::Exam.create(heading: 'Final Exam', to: Date.today + 2, from: Date.today + 1) }

	describe 'GET #index' do
		context 'without filters' do
			it 'returns all exams' do
				get :index
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data'].length).to eq(2)
			end
		end

		context 'with date filters' do
			it 'filters exam by date range' do
				get :index, params: { date: { from: Date.today + 1, to: Date.today } }
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data'].length).to eq(2)
			end
		end
	end

	describe 'GET #show' do
		context 'when the exam exists' do
			it 'returns the exams' do
				get :show, params: { id: exam1.id }
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data']['id']).to eq(exam1.id.to_s)
			end
		end
	end
end
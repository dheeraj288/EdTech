require 'rails_helper'

RSpec.describe BxBlockDocumentstorage2::PublisherMyBookStoresController, type: :controller do
  before(:each) do
  	@role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @publisher = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "7988896478", bank_account_number: "987876765656", ifsc_code: "PUBL29087", publication_house_name: 'Ram Publications')
    @subject = FactoryBot.create(:subject, subject_name: "Physics") 
    @token = BuilderJsonWebToken::JsonWebToken.encode(@publisher.id)  
  end

  describe '#published_book_list' do 
    it 'returns a list of ebooks based on subject and search term' do
      publication_house_name = @publisher.publication_house_name
      ebook1 = FactoryBot.create(:ebook, title: 'Maths Book', subject: @subject.subject_name, author: 'John Doe', publisher: publication_house_name)
      ebook2 = FactoryBot.create(:ebook, title: 'Science Book', subject: @subject.subject_name, author: 'Jane Doe', publisher: publication_house_name)

      get :published_book_list, params: { token: @token, search_term: 'Science' }

      json_data = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
    end
  end
end
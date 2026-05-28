FactoryBot.define do
  factory :pdf, class: 'BxBlockContentManagement::Pdf' do
    pdf { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/file/logo.pdf'), 'application/pdf') }
  end
end
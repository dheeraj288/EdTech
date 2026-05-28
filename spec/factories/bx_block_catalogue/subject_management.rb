FactoryBot.define do
  factory :subject_management, class: 'BxBlockCatalogue::SubjectManagement' do
    association :subject
    association :account
  end
end
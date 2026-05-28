FactoryBot.define do
  factory :school_admin, class: 'AccountBlock::Account' do
    email { FFaker::Internet.email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    role { BxBlockRolesPermissions::Role.find_by(name: 'School Admin') || association(:role, name: 'School Admin') }
    association :school, factory: :school
    full_phone_number {"1234512345"}

    # Add any additional attributes and associations required for `SchoolAdmin`
  end
end
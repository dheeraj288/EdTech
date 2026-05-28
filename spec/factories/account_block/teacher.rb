FactoryBot.define do
  factory :teacher, class: 'AccountBlock::Account' do
    email { FFaker::Internet.email }
    first_name do
      name = FFaker::Name.last_name
      name = "#{rand(1000)}_#{name}_#{rand(1010)}"
      name
    end
    last_name { FFaker::Name.last_name }
    role { BxBlockRolesPermissions::Role.find_by(name: 'Teacher') || association(:role, name: 'Teacher') }
    association :school, factory: :school
    teacher_unique_id {rand(100..9999)}
    full_phone_number { "0987654321" }   
  end
end
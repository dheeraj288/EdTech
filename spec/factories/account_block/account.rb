FactoryBot.define do
	factory :account, class: "AccountBlock::Account" do
		first_name do
		  name = FFaker::Name.last_name
		  name = "#{rand(1000)}_#{name}_#{rand(1010)}"
		  name
		end
		last_name {FFaker::Name.first_name}
		# full_phone_number {FFaker::PhoneNumber.phone_number}
		full_phone_number { "1234567890" }
		email {FFaker::Internet.email}
		guardian_email {FFaker::Internet.email}
		guardian_name {FFaker::Name.first_name}
		guardian_contact_no {FFaker::PhoneNumber.phone_number}
		teacher_unique_id {rand(100..99999090909)}
		employee_unique_id {rand(100..9999000000)}	
		student_unique_id {"STUDD#{rand(101..999199999)}"}
		bank_account_number{rand(100..99999999999999)}
		ifsc_code{FFaker::Number.number}
		publication_house_name do
		  name = FFaker::Name.last_name
		  name = "#{rand(1000)}_#{name}_#{rand(1010)}"
		  name
		end
	end
end
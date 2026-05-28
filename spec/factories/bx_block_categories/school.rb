FactoryBot.define do
	factory :school, class: "BxBlockCategories::School" do
		
		name do
		  name = FFaker::Name.last_name
		  name = "#{rand(1000)}_#{name}_#{rand(1010)}"
		  name
		end
		principal_name {FFaker::Name.first_name}
		phone_number {FFaker::PhoneNumber.phone_number}
		email do
     		email = FFaker::Internet.email
			email = "#{FFaker::Name.first_name.downcase}a#{rand(10009090909090)}@gmail.com" unless email.match?(/\A\w+@\w+\.[a-zA-Z]{2,}\z/)
	        email
   		end
		board {"HBSE"}
	end
end
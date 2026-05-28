module BxBlockMultipageforms2UserProfiles; end

ActiveAdmin.register BxBlockMultipageforms2::UserProfile, as: "UserProfile" do

  permit_params :first_name, :last_name, :phone_number, :email, :gender, :country, :industry, :message
  actions :all, :except => [:new, :edit, :destroy]
 
end

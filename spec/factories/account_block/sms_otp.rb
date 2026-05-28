FactoryBot.define do
    factory :sms_otp, class: AccountBlock::SmsOtp do
        full_phone_number {"917389990934"}
        pin {111111}
    end
end
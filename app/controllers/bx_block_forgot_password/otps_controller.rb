module BxBlockForgotPassword
  class OtpsController < ApplicationController

def create
  json_params = jsonapi_deserialize(params)
  if json_params['email'].present?
    account = AccountBlock::Account.where("LOWER(email) = ? AND activated = ?",json_params['email'].downcase,true).first
    return render json: {
      errors: [{
        otp: 'Account not found',
      }],
    }, status: :not_found if account.nil?

    email_otp = AccountBlock::EmailOtp.new(jsonapi_deserialize(params))
    if email_otp.save
      render json: serialized_email_otp(email_otp, account.id),
        status: :created
    else
      render json: {
        errors: [email_otp.errors],
      }, status: :unprocessable_entity
    end
  else
    return render json: {
      errors: [{
        otp: 'Email required',
      }],
    }, status: :unprocessable_entity
  end
end

private

def send_email_for(otp_record, account)
  EmailOtpMailer
    .with(otp: otp_record, account: account)
    .otp_email.deliver
end

def serialized_email_otp(email_otp, account_id)
  token = token_for(email_otp, account_id)
  EmailOtpSerializer.new(
    email_otp,
    meta: { token: token, otp: email_otp.pin }
  ).serializable_hash
end

def token_for(otp_record, account_id)
  BuilderJsonWebToken.encode(
    otp_record.id,
    { 
      type: otp_record.class,
      account_id: account_id 
    },
    10.minutes.from_now,
  )
end
  end
end
module BxBlockForgotPassword
  class PasswordsController < ApplicationController
    def create
      token = BuilderJsonWebToken.decode(create_params['token'])
      otp = token.type.constantize.find(token.id) 
      return render json: { errors: 'Email not verified' }, status: :unprocessable_entity unless otp.activated

      return render json: { errors: "Confirm password can't be blank" }, status: :unprocessable_entity if create_params[:confirm_password].blank?

  password = create_params[:new_password]
  return unless validate_password(password)

  if create_params[:token].present? && password.present?
    return render json: { errors: 'New and Confirm Password must match' }, status: :unprocessable_entity unless password == create_params[:confirm_password]

    account = AccountBlock::Account.find_by(id: token.account_id)
    if account.present?
      account.update(password: password)
      send_email_for(account)
      render json: { message: 'Password updated successfully' }, status: :ok
    else
      render json: { errors: 'Account not found' }, status: :unprocessable_entity
    end
  end
rescue StandardError => e
  render json: { errors: [{ errors: e.message }] }, status: :unprocessable_entity
end

private

def validate_password(password)
  error_message = case
                  when password.blank?
                    "New Password can't be blank"
                  when password.length < 8
                    'Must be minimum 8 characters'
                  when !password.match(/\d/)
                    'Must contain at least 1 number'
                  when !password.match(/[!@#$%^&*(),.?":{}|<>]/)
                    'Must contain at least one special character'
                  else
                    nil
                  end

  if error_message
    render json: { errors: [{ account: error_message }] }, status: :unprocessable_entity
    return false
  end
  true
end

def create_params
  params.require(:data)
        .permit(:token, :new_password, :confirm_password)
end

def send_email_for(account)
  EmailOtpMailer
    .with(account: account)
    .confirm_email.deliver
end
  end
end
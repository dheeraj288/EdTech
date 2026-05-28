module AccountBlock
  class AccountsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation

    before_action :validate_json_web_token, only: [:deactivate,:search, :change_email_address, :change_phone_number, :specific_account, :logged_user]

    SCHOOL_NAME_INVALID = "School name is invalid"
    CONTACT_NUMBER_INVALID = "Contact Number is invalid"
    ALREADY_REGISTRED = "Already registred"

    def create
      account = AccountBlock::Account.find(params[:id])
      if update_params[:pin] != params[:data][:confirm_pin]
        return render json: {message: "confirm pin is wrong"}
      end
      if account.activated == true
        return render json: {errors: ALREADY_REGISTRED}
      end
      updated_account = account.update(pin: update_params[:pin], activated: true) if update_params[:pin].present?

      if updated_account
        token, refresh = generate_tokens(account.id)
        return render json: AccountBlock::AccountSerializer.new( account, meta: {
            token: token, refresh_token: refresh}).as_json.merge({step: 4})
      else
        render json: account.errors, status: :unprocessable_entity
      end
   end

    def update
      account = AccountBlock::Account.find_by(id: params[:id])
      bank_detail = BxBlockKnowyourcustomerkycverification2::BankDetail.find_by(user_id: params[:id])
      if bank_detail.present?
        kyc_status = bank_detail.is_kyc_verified? ? 1 : 0
      else
        kyc_status = 0
      end
      account.update(update_params)
      return render json: AccountBlock::AccountSerializer.new(account).as_json.merge({step: 2, account_status: kyc_status})
    end

    def show
      account = AccountBlock::Account.find_by(id: params[:id])
      return render json: AccountBlock::AccountSerializer.new(account).as_json.merge({step: 1})
    end

    def user_data
      case params[:type]
      when "Student"
        for_student
      when "Teacher"
        for_teacher
      when "School Admin"
       for_school_admin
      when "Publisher"
        for_publisher
      else
        render json: {errors: [
          {account: "Invalid User Type"}
        ]}, status: :unprocessable_entity
      end
    end

    def for_student
      @student = AccountBlock::Account.where(student_unique_id: params[:data][:unique_id]).last
      if @student.present?
        (@student.activated && @student.pin.present?) ? (render json: { errors: ALREADY_REGISTRED }) : student_errors
      else
        render json: { errors: "Please provide valid student id" }
      end
    end
    def for_teacher
      @teacher = AccountBlock::Account.where(teacher_unique_id: params[:data][:unique_id], school_id: params[:data][:school_id]).last
      if @teacher.nil?
        render json: { errors: "Please provide valid unique_id" }
      elsif @teacher.activated && @teacher.pin.present?
        render json: { errors: ALREADY_REGISTRED }
      elsif params[:data][:contact_number] != @teacher.full_phone_number
        render json: { errors: CONTACT_NUMBER_INVALID }
      else
        render json: AccountBlock::AccountSerializer.new(@teacher).as_json.merge({ step: 1 })
      end
    end
    def for_school_admin
      @school_admin = AccountBlock::Account.where(email: params[:data][:email].downcase).last
      if @school_admin.present?
        condition = @school_admin.activated && @school_admin.pin.present?
        condition ? render(json: { errors: "ALREADY_REGISTERED" }) : school_admin_errors
      else 
        return render json: {errors: "Please provide valid email"}
      end
    end

    def for_publisher
      @publisher = AccountBlock::Account.where(email: params[:data][:email].downcase).last
      if @publisher.present?
        condition = @publisher.activated && @publisher.pin.present?
        condition ? render(json: { errors: ALREADY_REGISTRED }) :  publisher_errors
      else 
        return render json: {errors: "Account is not exist"}
      end
    end

    def student_errors
      if params[:data][:school_id].to_i != @student.school_id
        return render json: {errors: SCHOOL_NAME_INVALID}
      end
      if params[:data][:email].present? && @student.guardian_email&.downcase != params[:data][:email].downcase
        return render json: {errors: "Guardian Email is invalid"}
      end
      return render json: AccountBlock::AccountSerializer.new(@student).as_json.merge({step: 1})
    end

    def publisher_errors
      if params[:data][:publication_name].downcase != @publisher.publication_house_name.downcase
        return render json: {errors: "Publication name is invalid"}
      end
      if params[:data][:contact_number] != @publisher.full_phone_number
        return render json: {errors: CONTACT_NUMBER_INVALID}
      end
      return render json: AccountBlock::AccountSerializer.new(@publisher).as_json.merge({step: 1})
    end
       

    def school_admin_errors
      if params[:data][:school_id].to_i != @school_admin.school_id
        return render json: {errors: SCHOOL_NAME_INVALID}
      end
      if params[:data][:contact_number] != @school_admin.full_phone_number
        return render json: {errors: CONTACT_NUMBER_INVALID}
      end
      return render json: AccountBlock::AccountSerializer.new(@school_admin).as_json.merge({step: 1})
    end

    def validate_unique_id
      case params[:data][:type]
      when "Student"
        @st = AccountBlock::Account.where(student_unique_id: params[:data][:unique_id]).last
      when "Publisher"
        @st = AccountBlock::Account.where(email: params[:data][:email].downcase).last
      when "School Admin"
        @st = AccountBlock::Account.where(email: params[:data][:email].downcase).last
      when "Teacher"
        @st = AccountBlock::Account.where(teacher_unique_id: params[:data][:unique_id], school_id: params[:data][:school_id]).last
      else
        return render json: {errors: [
          {account: "Please Provide valid details"}
        ]}, status: :unprocessable_entity
      end
        
      if @st.present?
        return render json: AccountBlock::AccountSerializer.new(@st), status: :ok
      else
        return render json: {errors: "Please provide valid details"}
      end
    end

    def deactivate
      account = AccountBlock::Account.find(@token.id)
      if account.activated 
        account.update(activated: false)
        render json: { message: "Your account has been deactivated." }      
      else
        render json: { errors: ["Your account is already deactivated."] }, status: :unprocessable_entity
      end
    end



    def generate_tokens(account_id)
      [
        BuilderJsonWebToken.encode(account_id, 6.months.from_now, token_type: 'sign_up'),
        BuilderJsonWebToken.encode(account_id, 1.year.from_now, token_type: 'refresh')
      ]
    end

    def update_params
      params.require(:data).permit(:ifsc_code, :bank_account_number, :publication_house_name, :guardian_name, :first_name, :guardian_contact_no, :pin, :role_id, :full_phone_number)
    end
  end
end

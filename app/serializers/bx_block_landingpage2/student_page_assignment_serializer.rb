module BxBlockLandingpage2
    class StudentPageAssignmentSerializer < BuilderBase::BaseSerializer
      include FastJsonapi::ObjectSerializer
      attributes :assignment_title, :subject_name
  
      attribute :assignment_title do |object|
        object.title 
      end
  
      attribute :subject_name do |object|
        object.subject_management&.subject&.subject_name
      end
  
      attribute :assigned_by do |object|
        teacher = AccountBlock::Account.find_by(id: object.account_id)
        teacher&.first_name
      end

      attributes :assignment_pdf do |object, params|
        if object.assignment.attached? && params[:host].present?
          params[:host] + Rails.application.routes.url_helpers.rails_blob_url(object.assignment, only_path: true, host: params[:host])
        else
            ''
        end
      end

      attributes :thumbnail do |object, params|
        if object.thumbnail.attached? && params[:host].present?
          params[:host] + Rails.application.routes.url_helpers.rails_blob_url(object.thumbnail, only_path: true, host: params[:host])
        else
            ''
        end
      end

      attributes :mark_as_complete do |object, params|
        account = AccountBlock::Account.find(params[:current_user_id]) rescue nil
        assignment = account.student_assignments.find_by(assignment_id: object.id) rescue nil
        if assignment.present?
          assignment.mark_as_complete
        else
          false
        end
      end

    end
  end
module BxBlockLandingpage2
    class StudentAssignmentSerializer < BuilderBase::BaseSerializer
      include FastJsonapi::ObjectSerializer
      attributes :assignment_title, :subject_name, :date_assigned

      attribute :assignment_title do |object|
        object.title 
      end
  
      attribute :subject_name do |object|
        object.subject_management&.subject&.subject_name
      end
  
      attribute :date_assigned do |object|
        object.created_at.strftime("%-d %b %Y")
      end
  
      attribute :assignment_status do |object, params|
        account = AccountBlock::Account.find(params[:student_id])
        assignment = account.student_assignments.find_by(assignment_id: object.id)
        if assignment.present?
          assignment.status
        else
          false
        end
      end

      attribute :assignment_download do |object, params|
        account = AccountBlock::Account.find(params[:student_id])
        assignment = account.student_assignments.find_by(assignment_id: object.id)
        if assignment.present?
          assignment.download
        else
          false
        end
      end
    end
  end
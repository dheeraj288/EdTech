module BxBlockCatalogue
  class AssignmentSerializer < BuilderBase::BaseSerializer
    attributes :id, :title, :description

    attributes :assignment_pdf_url do |object, params|
    	if object.assignment.attached? && params[:host].present?
			  params[:host] + Rails.application.routes.url_helpers.rails_blob_url(object.assignment, only_path: true, host: params[:host])
			else
					''
			end
		end

		attributes :teacher_name do |object| 
    	AccountBlock::Account.find_by(id: object.account_id).first_name rescue nil
  	end
	
  	attributes :subject do |object| 
    	BxBlockCatalogue::Subject.find_by(id: object.subject_id).subject_name rescue nil
  	end

    attributes :class do |object|
      BxBlockCategories::SchoolClass.find(object.school_class_id).class_number rescue nil
    end

    attributes :division do |object|
      BxBlockCategories::ClassDivision.find(object.class_division_id).division_name rescue nil
    end

    attributes :assignment_download do |object, params|
      account = AccountBlock::Account.find(params[:current_user_id]) rescue nil
        assignment = account.student_assignments.find_by(assignment_id: object.id)  rescue nil 
        if assignment.present?
          assignment.assignment_download
        else
          false
        end
    end

    attributes :assignment_complete do |object, params|
      account = AccountBlock::Account.find(params[:current_user_id]) rescue nil
        assignment = account.student_assignments.find_by(assignment_id: object.id) rescue nil
        if assignment.present?
          assignment.mark_as_complete
        else
          false
        end
    end

    attributes :date_assigned do |object|
      object.created_at.strftime("%-d %b %Y") rescue nil
    end

    attributes :thumbnail_url do |object, params|
        if object.thumbnail.attached? && params[:host].present?
          params[:host] + Rails.application.routes.url_helpers.rails_blob_url(object.thumbnail, only_path: true, host: params[:host])
        else
            ''
        end
    end

    attributes :download_count do |object|
      total_students_count = object.class_division.accounts.where(role_id: BxBlockRolesPermissions::Role.where(name: "Student")).count
      assignments_count = object.student_assignments.where(assignment_download: true).count
      "#{assignments_count}/#{total_students_count}"
    end
	end
end
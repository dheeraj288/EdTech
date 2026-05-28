module BxBlockDocumentstorage2
  class StudentSerializer < BuilderBase::BaseSerializer
  	include FastJsonapi::ObjectSerializer
    attributes :id, :student_unique_id, :first_name

    attributes :class do |object| 
    	BxBlockCategories::SchoolClass.find_by(id: object.school_class_id).class_number
  	end

  	attributes :division do |object| 
      BxBlockCategories::ClassDivision.find_by(id: object.class_division_id).division_name
    end

    attributes :assigned_by do |object, params|
      assigned_by = if params[:ebook_id].present?
               teacher_ids = BxBlockBulkUploading::EbookAllotment.where(ebook_id: params[:ebook_id], student_id: object.id)&.pluck(:account_id)
               teachers = AccountBlock::Account.where(id: teacher_ids)
               teachers.first&.first_name
             end
      assigned_by || nil
    end

    attributes :date_assigned do |object, params|
      date = if params[:ebook_id].present?
               alloted_dates = BxBlockBulkUploading::EbookAllotment.where(ebook_id: params[:ebook_id], student_id: object.id)&.pluck(:alloted_date)
               alloted_dates.first&.strftime("%-d %b %Y")
             end
      date || nil
    end

    attributes :ebook_status do |object| 
      object.ebook_status || false
    end

    attributes :ebook_download do |object| 
      object.ebook_download || false
    end
	end
end
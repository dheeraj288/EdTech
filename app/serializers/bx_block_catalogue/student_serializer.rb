module BxBlockCatalogue
  class StudentSerializer < BuilderBase::BaseSerializer
  	include FastJsonapi::ObjectSerializer
    attributes :id, :first_name, :student_unique_id

    attributes :class do |object| 
    	BxBlockCategories::SchoolClass.find_by(id: object.school_class_id).class_number
  	end

  	attributes :division do |object| 
      BxBlockCategories::ClassDivision.find_by(id: object.class_division_id).division_name
    end

    attributes :video_status do |object, params|
      video = object.student_videos.find_by(videos_lecture_id: params[:video_lecture_id])
      video.present? ? video.status : false
    end

    attributes :assignment_status do |object, params|
      assignment = object.student_assignments.find_by(assignment_id: params[:assignment_id])
      assignment.present? ? assignment.mark_as_complete : false
    end

    attributes :assignment_download do |object, params|
      assignment = object.student_assignments.find_by(assignment_id: params[:assignment_id])
      assignment.present? ? assignment.assignment_download : false
    end

    attributes :ebook_status do |object| 
      object.ebook_status || false
    end

    attributes :ebook_download do |object| 
      object.ebook_download || false
    end

    attributes :date_assigned do |object, params| 
      date = if params[:video_lecture_id].present?
              BxBlockCatalogue::VideosLecture.find_by(id: params[:video_lecture_id])&.created_at
             elsif params[:assignment_id].present?
               BxBlockCatalogue::Assignment.find_by(id: params[:assignment_id])&.created_at
             elsif params[:ebook_allotment_id].present?
               BxBlockBulkUploading::EbookAllotment.find_by(id: params[:ebook_allotment_id])&.alloted_date
             end
      date.strftime("%-d %b %Y")  rescue nil
    end
	end
end
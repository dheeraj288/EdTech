module BxBlockDocumentstorage2
  class TeacherSerializer < BuilderBase::BaseSerializer
  	include FastJsonapi::ObjectSerializer
    attributes :id, :teacher_unique_id, :first_name

    attributes :date_downloaded do |object, params|
      date = if params[:ebook_id].present?
               date_downloaded = BxBlockCatalogue::StudentAssignment.where(ebook_id: params[:ebook_id], account_id: object.id).pluck(:downloaded_date)
               date_downloaded.first&.strftime("%-d %b %Y")
             end
      date || nil
    end
	end
end
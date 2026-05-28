module BxBlockLandingpage2
  class LandingpageSerializer < BuilderBase::BaseSerializer
    attribute :name do |acc|
      acc.try(:first_name)
    end

    attribute :student_id do |acc|
      acc.try(:student_unique_id)
    end

    attribute :class do |acc|
      acc&.class_division&.school_class&.class_number
    end

    attribute :division do |acc|
      acc&.class_division&.division_name
    end

    attribute :department do |acc|
      acc.class_division.department rescue nil
    end

    attribute :guardian_email do |acc|
      acc.try(:guardian_email)
    end

    attributes :photo do |object, params|
      if object.try(:profile).try(:photo).try(:attached?)
        host_url = params[:host] 
        host_url + Rails.application.routes.url_helpers.rails_blob_url(object.try(:profile).try(:photo), only_path: true, host: host_url)
      else
        ''
      end
    end

    attribute :assigned do |object, params|
     allotment = BxBlockBulkUploading::EbookAllotment.find_by(ebook_id:params[:ebook_id], student_id: object.id)
     allotment.present? ? true : false
    end

    attribute :is_assigned_ebook do |object, params|
      BxBlockBulkUploading::EbookAllotment.find_by(student_id: object.id, ebook_id: params[:ebook_id])&.is_assigned_ebook || false 
    end

    attribute :assignment_downloaded do |object|
      ass = object.student_assignments&.count
      ass_download = object.student_assignments&.where(assignment_download: true)&.count
      "#{ass_download}/#{ass}"
    end

    attribute :ebook_downloaded do |object|
      assigned_ebooks = BxBlockBulkUploading::EbookAllotment.where(student_id: object.id, is_assigned_ebook: true)
      downloaded_ebooks = assigned_ebooks&.where(download: true)
      assigned_ebooks_count = assigned_ebooks&.count
      downloaded_ebooks_count = downloaded_ebooks&.count
      "#{downloaded_ebooks_count}/#{assigned_ebooks_count}"
    end
  end
end

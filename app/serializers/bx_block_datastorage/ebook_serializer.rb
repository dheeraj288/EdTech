module BxBlockDatastorage
  class EbookSerializer < BuilderBase::BaseSerializer
    attributes :title, :author, :edition, :publisher,:formats_available, :language, :description, :price, :board, :school_class_id, :subject
       
    attributes :publication_date do |object|
      # object.publication_date.strftime("%-d %b %Y")
    end
    
    attribute :images do |object, params|
      if object.images.attached?
        host = params[:host] || ''
        object.images.map do |image|
          url = host + Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true)
          { url: url }
        end
      else
        []
      end
    end

    attributes :pdf do |object, params|
        if object.pdf.attached?
          host = params[:host] || ''
          url = host + Rails.application.routes.url_helpers.rails_blob_url(object.pdf, only_path: true)
        else
          ''
        end
    end

    attributes :downloads do |object, params|
      object.present? ? true : false
    end

    attributes :date_assigned do |object|
    #   object.ebook_allotments.first.alloted_date.strftime("%-d %b %Y") if object.ebook_allotments.present?
    # rescue nil
    end

    attributes :status do |object|
    #   (object.ebook_allotments.first.completed if object.ebook_allotments.present?) || false
    # rescue nil
    end

    attributes :ebook_completed do |object, params|
      BxBlockCatalogue::StudentAssignment.exists?(account_id: params[:current_user_id], ebook_id: object.id, mark_as_complete_ebook: true)
    end

    attributes :size do |object|
      # pdf_size = object.pdf.attached? ? object.pdf.blob.byte_size : 0
      # ActionController::Base.helpers.number_to_human_size(pdf_size)
    end
  end
end
   
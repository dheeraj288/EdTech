module BxBlockDocumentstorage2
    class EbookSerializer < BuilderBase::BaseSerializer
      attributes :title, :author, :edition, :publisher,:formats_available, :language, :description, :price, :board, :school_class_id, :subject
         
      attributes :publication_date do |object|
        object.publication_date.strftime("%-d %b %Y")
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
  
      attributes :downloads do |object| 
        (object.ebook_allotments.first.download if object.ebook_allotments.present?
            ) || false
      rescue nil
      end
  
      attributes :date_assigned do |object|
        object.ebook_allotments.first.alloted_date if object.ebook_allotments.present?
      rescue nil
      end
  
      attributes :status do |object|
        (object.ebook_allotments.first.completed if object.ebook_allotments.present?) || false
      rescue nil
      end
  
      attributes :size do |object|
        pdf_size = object.pdf.attached? ? object.pdf.blob.byte_size : 0
        ActionController::Base.helpers.number_to_human_size(pdf_size)
      end    
     
      attributes :pages do |object|
        begin
          if object.pdf.attached?
            pdf_data = object.pdf.download.force_encoding('BINARY')
            pdf_info = PDF::Reader.new(StringIO.new(pdf_data))
            pdf_info.pages.count
          else
            0  
          end
        rescue PDF::Reader::MalformedPDFError => e
          Rails.logger.error "Error reading PDF file: #{e.message}"
          "Error reading PDF"
        rescue ActiveStorage::FileNotFoundError => e
          Rails.logger.error "PDF file not found: #{e.message}"
          "PDF file not found"
        end
      end
    end
  end
     
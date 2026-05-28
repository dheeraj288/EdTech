module BxBlockShoppingCart
  class EbookSerializer < BuilderBase::BaseSerializer
    attributes :title, :author, :edition, :publisher, :publication_date, :price, :board, :school_class_id, :subject, :language

    attributes :size do |object|
      pdf_size = object.pdf.attached? ? object.pdf.blob.byte_size : 0
      "#{EbookSerializer.format_byte_size(pdf_size)}"
    end

    # attributes :pages do |object|
    #   pdf_data = object.pdf.download if object.pdf.attached?
    #   return '0' unless pdf_data

    #   pdf_info = PDF::Reader.new(StringIO.new(pdf_data))
    #   pdf_info.pages.count.to_s
    # end 
    attributes :pages do |object|
      begin
        pdf_data = object.pdf.attached? ? object.pdf.download.force_encoding('BINARY') : ''
        pdf_info = PDF::Reader.new(StringIO.new(pdf_data))
        "#{pdf_info.pages.count}"
      rescue PDF::Reader::MalformedPDFError => e
        Rails.logger.error "Error reading PDF file: #{e.message}"
        "Error reading PDF"
      end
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
    
    def self.format_byte_size(size_in_bytes)
      units = %w(B KB MB GB TB)
      return '0B' if size_in_bytes.zero?

      exp = (Math.log(size_in_bytes) / Math.log(1024)).to_i
      exp = 4 if exp > 4 # Max out at TB
      "%.2f %s" % [size_in_bytes / 1024 ** exp, units[exp]]
    end
  end
end

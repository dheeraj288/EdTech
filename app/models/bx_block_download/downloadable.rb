module BxBlockDownload
  class Downloadable < BxBlockDownload::ApplicationRecord
    self.table_name = :bx_block_download_downloadables
    
    include Wisper::Publisher
    include ActiveStorage::Blob::Analyzable

    has_many_attached :files

    validates :files, :reference_id, :reference_type, presence: true

    validate :validate_files_content_type

    private

    def validate_files_content_type
      files.each do |file|
        unless file.content_type.in?(%w[image/png image/jpeg application/pdf]) # Adjust allowed types as needed
          errors.add(:files, "must be a PNG, JPEG, or PDF")
        end
      end
    end
  end
end

module BxBlockAttachment
  class FileAttachmentSerializer < BuilderBase::BaseSerializer
    attributes(:name, :description, :embeded_code, :tag, :content_type, :thumnail, :is_active, :created_at,
               :updated_at, :created_by)
    
  end
end

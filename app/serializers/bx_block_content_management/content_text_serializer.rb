module BxBlockContentManagement
  class ContentTextSerializer < BuilderBase::BaseSerializer
    attributes :id, :headline, :content, :images, :videos,:hyperlink, :affiliation ,:created_at, :updated_at
  end
end

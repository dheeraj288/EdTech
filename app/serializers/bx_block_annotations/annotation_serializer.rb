module BxBlockAnnotations
  class AnnotationSerializer < BuilderBase::BaseSerializer

    attributes *[
      :title,
      :description
    ]
  end
end

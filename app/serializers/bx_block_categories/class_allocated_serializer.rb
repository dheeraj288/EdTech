module BxBlockCategories
  class ClassAllocatedSerializer < BuilderBase::BaseSerializer
    attribute :class do |subj|
      class_subject = BxBlockCatalogue::Subject.find(subj.subject_id) rescue nil
    	class_subject.class_division.school_class.class_number rescue nil 
    end

    attribute :class_division do |subj|
      class_subject = BxBlockCatalogue::Subject.find(subj.subject_id) rescue nil
    	class_subject.class_division.division_name rescue nil 
    end

    attribute :subject do |subj|
      class_subject = BxBlockCatalogue::Subject.find(subj.subject_id) rescue nil
      class_subject.subject_name rescue nil
    end
  end
end

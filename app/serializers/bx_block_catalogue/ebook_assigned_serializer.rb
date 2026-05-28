module BxBlockCatalogue
  class EbookAssignedSerializer < BuilderBase::BaseSerializer

		attributes :ebook_name do |object| 
    	object.ebook.title rescue nil
  	end

  	attributes :subject do |object| 
      object.ebook.subject rescue nil
  	end

  	attributes :class do |object|
  		# BxBlockCategories::SchoolClass.find_by(class_number: object.ebook.school_class_id) rescue nil
      object.ebook.school_class_id.to_i rescue nil

  	end

  	# attributes :division do |object|
  	# 	BxBlockCategories::ClassDivision.find_by(id: object.class_division_id).division_name rescue nil
  	# end

    attributes :download_count do |object|
      ebook = object.ebook
      ebook_download_count = ebook.ebook_allotments.where(download: true).count
      student_ids = ebook.ebook_allotments.pluck(:student_id)
      total_students_count = AccountBlock::Account.where(id: student_ids).count
      "#{ebook_download_count}/#{total_students_count}"
    end
	end
end
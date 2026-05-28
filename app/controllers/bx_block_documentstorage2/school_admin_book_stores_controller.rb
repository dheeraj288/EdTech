module BxBlockDocumentstorage2
  class SchoolAdminBookStoresController < ApplicationController
    before_action :current_user

    def student_details_ebooks
      if authorized_user?
        initialize_data
        render_response
      else
        render_unauthorized_user
      end
    end

    private

    def authorized_user?
      current_user.present? && current_user.role.name == "School Admin"
    end

    def initialize_data
      @school = current_user.school
      @school_class = fetch_school_class
      @class_division_name = fetch_class_division
      @available_classes = fetch_classes
      @class_division = fetch_class_divisions
      @class_id = find_class_id(params[:school_class])
      @class_division_id = find_class_division_id(params[:school_class], params[:division])
      @student_ids = fetch_student_ids
      @students = fetch_students
      @teachers = fetch_teachers
    end

    def render_response
      case params[:type]
      when 'Student'
        render_students_response
      when 'Teacher'
        render_teachers_response
      else
        render_combined_response
      end
    end

    def render_students_response
      render json: { students: serialize_students(@students || []), students_count: @students&.total_count || 0 }
    end

    def render_teachers_response
      render json: { teachers: serialize_teachers(@teachers), teachers_count: @teachers&.total_count || 0 }
    end

    def render_combined_response
      render json: {
        students: serialize_students(@students || []),
        students_count: @students&.total_count || 0,
        teachers: serialize_teachers(@teachers),
        teachers_count: @teachers&.total_count || 0,
        school_class: @school_class,
        class_division: @class_division_name
      }, status: :ok
    end

    def render_unauthorized_user
      render json: { message: "Invalid User!" }, status: :unprocessable_entity
    end

    def fetch_students
      accounts = BxBlockRolesPermissions::Role.find_by(name: 'Student').accounts&.where(school_id: @school&.id)
      students = accounts&.where(id: @student_ids) if @student_ids.present?
      if @class_id.present?
        students = students&.where(school_class_id: @class_id)
      end
      if @class_division_id.present? && @class_id.present?
        students = students&.where(school_class_id: @class_id, class_division_id: @class_division_id)
      end
      students = students.page(params[:page]).per(params[:per_page]) if students.present? 
    end

    def fetch_teachers
      teachers_ids = BxBlockCatalogue::StudentAssignment.where(ebook_id: params[:ebook_id], ebook_download: true).pluck(:account_id)
      BxBlockRolesPermissions::Role.find_by(name: 'Teacher').accounts&.where(id: teachers_ids).page(params[:page]).per(params[:per_page])
    end

    def fetch_classes
      BxBlockCategories::SchoolClass.where(school_id: @school&.id).pluck(:id, :class_number)
    end

    def fetch_class_divisions
      BxBlockCategories::ClassDivision.where(school_id: @school&.id).pluck(:id, :division_name)
    end

    def fetch_school_class
      BxBlockCategories::SchoolClass.where(school_id: @school&.id).pluck(:class_number).sort
    end

    def fetch_class_division
      BxBlockCategories::ClassDivision.where(school_id: @school&.id).pluck(:division_name).uniq.sort
    end

    def find_class_id(search_class)
      @school&.school_classes&.find_by(class_number: search_class)&.id
    end

    def find_class_division_id(search_class, search_division)
      school_class = @school&.school_classes&.find_by(class_number: search_class)
      school_class&.class_divisions&.find_by(division_name: search_division)&.id
    end

    def fetch_student_ids
      BxBlockBulkUploading::EbookAllotment.where(ebook_id: params[:ebook_id]).pluck(:student_id).sort
    end

    def serialize_students(students)
      StudentSerializer.new(students, serialization_options).serializable_hash
    end

    def serialize_teachers(teachers)
      TeacherSerializer.new(teachers, serialization_options).serializable_hash
    end

    def serialization_options
      { params: { host: request.protocol + request.host_with_port, ebook_id: params[:ebook_id], current_user_id: current_user.id } }
    end

    def current_user
      @account ||= AccountBlock::Account.find_by(id: @token.id)
    end
  end
end

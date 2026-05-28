module BxBlockCatalogue
  class StudyMaterialsController < ApplicationController
    # before_action :current_user, only: :update_video_status

    def video_and_assignment_for_student
      if current_user.role.name == "Student"
        class_division_id = current_user.class_division&.id
        video_lectures = BxBlockCatalogue::VideosLecture.where(class_division_id: class_division_id)
        assignments = BxBlockCatalogue::Assignment.where(class_division_id: class_division_id).where.not( id: current_user.student_assignments.pluck(:assignment_id) )
        subjects = BxBlockCatalogue::Subject.all.map { |subject| { subject_name: subject.subject_name } } 
        type = params[:type]
        filter_subject = params[:subject_name]
        search_text = params[:video_search]

        if type == 'video'
          video_lectures = apply_video_filters(video_lectures, filter_subject, search_text) 
          render json: {
            video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
            video_count: video_lectures.count
            }, status: :ok
        elsif type == 'assignment'
          assignments = apply_assignment_filters(assignments, filter_subject)
          render json: {
            assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash, assignment_count: assignments.count
          }, status: :ok
        else
          render json: {
            video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
            assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
            subjects: subjects, video_count: video_lectures.count, assignment_count: assignments.count
          }, status: :ok
        end
      else
        render json: { message: "You are not authorized "}, status: 422
      end
    end

    def video_and_assignment(user_scope, type)
      school = current_user.school
      video_lectures = BxBlockCatalogue::VideosLecture.where(user_scope)
      assignments = BxBlockCatalogue::Assignment.where(user_scope)
      school_class = BxBlockCategories::SchoolClass.where(school_id: school.id).pluck(:class_number)
      class_division = BxBlockCategories::ClassDivision.where(school_id: school.id).pluck(:division_name).uniq.sort
      ebooks = BxBlockBulkUploading::EbookAllotment.where(user_scope).select('DISTINCT ON (ebook_id , school_id) ebook_allotments.*')
      search_class = params[:school_class]
      search_division = params[:division]

      @school_class = BxBlockCategories::SchoolClass.find_by(class_number: search_class, school_id: school.id)
      @division = BxBlockCategories::ClassDivision.find_by(division_name: search_division, school_class_id: @school_class&.id, school_id: school.id)
      case type
      when 'video'
        if search_class&.present? && search_division&.present?
          video_lectures = video_lectures.where(school_class_id: @school_class&.id, class_division_id: @division&.id)
        elsif search_class&.present?
          video_lectures = video_lectures.where(school_class_id: @school_class&.id)
        end
        { video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash, 
          video_count: video_lectures.count, school_class: school_class, class_division: class_division
         }
      when 'assignment'
        if search_class&.present? && search_division&.present?
          assignments = assignments.where(school_class_id: @school_class&.id, class_division_id: @division&.id)
        elsif search_class&.present?
          assignments = assignments.where(school_class_id: @school_class&.id)
        end
        { assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]),serialization_options).serializable_hash ,
          assignment_count: assignments.count , school_class: school_class, class_division: class_division
        }
      when 'ebook'
        if search_class&.present?
          ebooks = ebooks.where(ebook_class_id: search_class)
        end

        { ebook: BxBlockCatalogue::EbookAssignedSerializer.new(ebooks.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash, school_class: school_class, class_division: class_division , ebook_count: ebooks.size
         }
      else
        ebooks = ebooks.page(params[:page]).per(params[:per_page])
        ebook_count = ebooks.size
        {
          video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,

          ebooks:  BxBlockCatalogue::EbookAssignedSerializer.new(ebooks, serialization_options).serializable_hash,
          video_count: video_lectures.count,
          ebook_count: ebook_count,
          assignment_count: assignments.count , school_class: school_class, class_division: class_division
        }
      end

    end

    def video_and_assignment_for_teacher
      if current_user.role.name == 'Teacher'
        user_scope = { account_id: current_user.id }
        type = params[:type]
        data = video_and_assignment(user_scope, type)
        render json: data, status: :ok
      else
        render json: { message: "You are not authorized"}, status: 422
      end
    end

    def video_and_assignment_for_school_admin
      if current_user.role.name == 'School Admin'
        user_scope = { school_id: current_user.school_id }
        type = params[:type]
        data = video_and_assignment(user_scope, type)
        render json: data, status: :ok
      else
        render json: { message: "You are not authorized"}, status: 422
      end
    end

    def student_details(resource_type)
      resource = nil
      school = current_user.school
      school_class = BxBlockCategories::SchoolClass.where(school_id: school.id).pluck(:class_number)
      class_division = BxBlockCategories::ClassDivision.where(school_id: school.id).pluck(:division_name).uniq.sort
      search_class = params[:school_class]
      search_division = params[:division]
      @school_class = BxBlockCategories::SchoolClass.find_by(class_number: search_class, school_id: school.id)
      @division = BxBlockCategories::ClassDivision.find_by(division_name: search_division, school_class_id: @school_class&.id, school_id: school.id)
      case resource_type
      when 'video'
        resource = BxBlockCatalogue::VideosLecture.find_by(id: params[:video_id])
      when 'assignment'
        resource = BxBlockCatalogue::Assignment.find_by(id: params[:assignment_id])
      when 'ebook'
        ebook_allotment = BxBlockBulkUploading::EbookAllotment.find_by(id: params[:assign_ebook_id])
        resource = BxBlockBulkUploading::Ebook.find_by(id: ebook_allotment.ebook_id)
      else
        render json: { message: "Invalid type" }, status: 422
      end
      if resource_type == 'ebook'
        students = AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.where(name: "Student")).where(school_id: ebook_allotment&.school_id)
        if search_class&.present? && search_division&.present?
          students = students.where(school_class_id: @school_class&.id, class_division_id: @division&.id)
        elsif search_class&.present?
          students = students.where(school_class_id: @school_class&.id)
        end
        render json: {
          ebook: BxBlockBulkUploading::EbookSerializer.new(resource, serialization_options).serializable_hash,
          students: BxBlockCatalogue::StudentSerializer.new(students.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          students_count: students.count, school_class: school_class, class_division: class_division
        }, status: :ok  
      else  
        students = AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.where(name: "Student"))
                                        .where(class_division_id: resource&.class_division_id, school_class_id: resource&.school_class_id, school_id: resource&.school_id)

        render json: {
          "#{resource_type}": "BxBlockCatalogue::#{resource_type.capitalize}Serializer".constantize.new(resource,serialization_options).serializable_hash,
          students: BxBlockCatalogue::StudentSerializer.new(students.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          students_count: students.count, school_class: school_class, class_division: class_division 
        }, status: :ok
      end

    end

    def student_details_video
      student_details('video')
    end

    def student_details_assignment
      student_details('assignment')
    end

    def student_details_ebook
      student_details('ebook')
    end

    def update_video_status
      video = BxBlockCatalogue::VideosLecture.find_by(id: params[:data][:video_id])
      if video.present?
        @account.student_videos.find_or_create_by(videos_lecture_id: video.id, status: true)
        render json: {data: {message: 'Video lecture is completed'} }, status: :ok
      else
        render json: {data: {error: 'Video not found'} }, status: :not_found
      end
    end

    def fetch_definition
      word = params[:word]

      if word.blank?
        render json: {error: 'Word parameter is required'}, status: :bad_request
        return
      end

      url = URI("https://api.dictionaryapi.dev/api/v2/entries/en/#{word}")

      begin
        response = Net::HTTP.get(url)
        json_response = JSON.parse(response)
      rescue JSON::ParserError
        render json: {error: 'Error parsing JSON response'}, status: :internal_server_error
        return
      rescue StandardError => e
        render json: {error: e.message}, status: :internal_server_error
        return
      end
      definitions = json_response.flat_map do |entry|
        entry['meanings'].flat_map do |meaning|
          meaning['definitions'].map{|definition| definition['definition']}
        end
      end
      render json: {definitions: definitions}
    end

    def video_and_assignment_search_for_student
      if current_user.role.name == "Student"
        class_division_id = current_user.class_division&.id
        video_lectures = BxBlockCatalogue::VideosLecture.where(class_division_id: class_division_id)
        assignments = BxBlockCatalogue::Assignment.where(class_division_id: class_division_id).where.not( id: current_user.student_assignments.pluck(:assignment_id) )
        search_text = params[:text]

        video_lectures = apply_video_filters_for_text(video_lectures, search_text)
        assignments = apply_assignment_filters_for_text(assignments, search_text)

        render json: {
            video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
            assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
            video_count: video_lectures.count, assignment_count: assignments.count
          }, status: :ok
      else
        render json: { message: "You are not authorized "}, status: 422
      end
    end

    def ebooks_assignments_search_for_student
      if current_user.role.name == "Student"
        @purchased_ebook_ids = fetch_purchased_ebook_ids
        @purchased_assigned_ebook_ids = fetch_ebook_ids
        @deleted_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: @account.id).pluck(:ebook_id).uniq.compact.sort
        @available_purchased_ebook_ids = @purchased_ebook_ids - @deleted_ebook_ids
        @available_purchased_assigned_ebook_ids = @purchased_assigned_ebook_ids - @deleted_ebook_ids
        purchased_ebooks = BxBlockBulkUploading::Ebook.where(id: @available_purchased_ebook_ids)
        purchased_assigned_ebooks = BxBlockBulkUploading::Ebook.where(id: @available_purchased_assigned_ebook_ids)
        assignment_ids = current_user.student_assignments.pluck(:assignment_id)
        assignments = BxBlockCatalogue::Assignment.where(id: assignment_ids)

        search_text = params[:text]

        purchased_ebooks = apply_ebook_filter_for_text(purchased_ebooks, search_text)
        purchased_assigned_ebooks = apply_ebook_filter_for_text(purchased_assigned_ebooks, search_text)
        assignments = apply_ebook_filter_for_text(assignments, search_text)

        render json: {
          purchased_ebook: BxBlockBulkUploading::EbookSerializer.new(purchased_ebooks.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          purchased_assigned_ebook: BxBlockBulkUploading::EbookSerializer.new(purchased_assigned_ebooks.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          purchased_ebook_count: purchased_ebooks.count,
          purchased_assigned_ebook_count: purchased_assigned_ebooks.count,
          assignment_count: assignments.count
        }, status: :ok
      else
        render json: { message: "You are not Authorized "}, status: 422
      end
    end

    def study_materials_search_for_teacher
      if current_user.role.name == 'Teacher'
        user_scope = { account_id: current_user.id }
        data = study_materials(user_scope)
        render json: data, status: :ok
      elsif current_user.role.name == 'School Admin'
        user_scope = { school_id: current_user.school_id }
        data = study_materials(user_scope)
        render json: data, status: :ok
      else
        render json: { message: "You Are Not Authorized"}, status: 422
      end
    end

    def study_materials(user_scope)
      video_lectures = BxBlockCatalogue::VideosLecture.where(user_scope)
      assignments = BxBlockCatalogue::Assignment.where(user_scope)
      all_ebooks = BxBlockBulkUploading::EbookAllotment.where(user_scope).select('DISTINCT ON (ebook_id , school_id) ebook_allotments.*')
      deleted_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: current_user.id).pluck(:ebook_id).uniq.compact.sort
      available_ebooks = all_ebooks.where.not(ebook_id: deleted_ebook_ids)
      ebook_ids = available_ebooks.pluck(:ebook_id)

      ebook = BxBlockBulkUploading::Ebook.where(id: ebook_ids)
      search_text = params[:text]

      video_lectures = apply_video_filters_for_text(video_lectures, search_text)
      assignments = apply_assignment_filters_for_text(assignments, search_text)

      filtered_ebooks = apply_ebook_filter_for_text(ebook, search_text)
      filtered_ebook_ids = filtered_ebooks.pluck(:id)

      ebooks = available_ebooks.where(ebook_id: filtered_ebook_ids)
      ebook_count = ebooks.size

      {
          video_lectures: BxBlockCatalogue::VideoSerializer.new(video_lectures.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          assignments: BxBlockCatalogue::AssignmentSerializer.new(assignments.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          ebooks:  BxBlockCatalogue::EbookAssignedSerializer.new(ebooks.page(params[:page]).per(params[:per_page]), serialization_options).serializable_hash,
          video_count: video_lectures.count,
          assignment_count: assignments.count,
          ebook_count: ebook_count
        }
    end

    private

    def fetch_purchased_ebook_ids
      BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @account.id, status: 'placed').pluck(:ebook_id).uniq.compact.sort
    end

    def fetch_ebook_ids
      ebook_ids = BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @account.id, status: 'placed').pluck(:ebook_id)
      BxBlockBulkUploading::EbookAllotment.where(student_id: @account.id, ebook_id: ebook_ids).pluck(:ebook_id).uniq.compact.sort
    end

    def apply_video_filters(video_lectures, filter_subject, search_text)
      if filter_subject.present?
        subject = BxBlockCatalogue::Subject.find_by(subject_name: filter_subject)
        video_lectures = video_lectures.where(subject_id: subject&.id)
      end

      video_lectures = video_lectures.where('title ILIKE ?', "%#{search_text}%") if search_text.present?

      video_lectures
    end

    def apply_assignment_filters(assignments, filter_subject)
      if filter_subject.present?
        subject = BxBlockCatalogue::Subject.find_by(subject_name: filter_subject)
        assignments = assignments.where(subject_id: subject&.id)
      end

      assignments
    end

    def apply_ebook_filter_for_text(ebooks, search_text)
      ebooks = ebooks.ransack(title_or_description_cont: search_text)
      ebooks.result
    end

    def apply_video_filters_for_text(video_lectures, search_text)
      # video_lectures = video_lectures.where('title ILIKE ? OR description ILIKE ?', "%#{search_text}%", "%#{search_text}%") if search_text.present?

      # video_lectures
      video_lectures = video_lectures.ransack(title_or_description_cont: search_text)
      video_lectures.result
    end

    def apply_assignment_filters_for_text(assignments, search_text)
      assignments = assignments.ransack(title_or_description_cont: search_text)
      assignments.result
    end

    def serialization_options
      { params: { host: request.protocol + request.host_with_port, video_lecture_id: params[:video_id], assignment_id: params[:assignment_id], ebook_allotment_id: params[:assign_ebook_id] , current_user_id: current_user.id } }
    end

    def current_user
      @account = AccountBlock::Account.find_by(id: @token.id)
    end
  end
end

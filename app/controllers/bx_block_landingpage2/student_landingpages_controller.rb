module BxBlockLandingpage2
	class StudentLandingpagesController < ApplicationController
    before_action :validate_json_web_token, only: [:assigned_assignment_index,:ebook_show_all, :hide_ebook, :mark_as_complete_assignment, :assignment_ebook_download, :mark_ebook_completed]
    before_action :current_user

    def ebook_show_all
      student = AccountBlock::Account.find_by(id: @token.id)
      class_id = student&.class_division&.school_class&.class_number
      @books = BxBlockBulkUploading::Ebook.where(school_class_id: class_id)

			if params[:subject].present?
				@books = @books.where(subject: params[:subject])
			end

			if params[:search_term].present?
        search_term = params[:search_term].downcase
        @books = @books.where("LOWER(title) LIKE ? OR LOWER(author) LIKE ?", "%#{search_term}%", "%#{search_term}%")
			end

      hidden_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: student.id).pluck(:ebook_id)
      @books = @books.where.not(id: hidden_ebook_ids)

      @books = @books.page(params[:page]).per(params[:per_page])
      total_count = @books.total_count
      if @books.present?
        student_landingpage_serializer = BxBlockBulkUploading::EbookSerializer.new(@books, serialization_options)
        render json:  student_landingpage_serializer.serializable_hash.merge(meta: { count: total_count }), status: :ok
      else
        render json: { error: 'No book found.' }, status: :not_found
      end
    end

    def hide_ebook
      student = AccountBlock::Account.find_by(id: @token.id)
      ebook = BxBlockBulkUploading::Ebook.find_by(id: params[:ebook_id])

      if student && ebook

        if params[:pin].present? && authenticate_pin(params[:pin])
          if params[:previously_downloaded].present?
            BxBlockBulkUploading::RemoveBook.create(account_id: student.id, ebook_id: ebook.id, previously_downloaded_status: params[:previously_downloaded])
            render json: { success: 'Ebook delete successfully.' }, status: :ok
          else
            BxBlockBulkUploading::RemoveBook.create(account_id: student.id, ebook_id: ebook.id)
            render json: { success: 'Ebook delete successfully.' }, status: :ok
          end
        else
          render json: { error: 'Invalid PIN. Please provide a valid PIN to delete the ebook.' }, status: :unprocessable_entity
        end

      end
    end

    def assigned_assignment_index
      @student = AccountBlock::Account.find_by(id: @token.id)
      classdivision = @student.class_division
      subject_managements = classdivision.subject_managements
      ids = subject_managements.pluck(:id)
      subject_filter = params[:subject]

      if subject_filter.present?
        subject_id = BxBlockCatalogue::Subject.find_by(subject_name: subject_filter)&.id
        ids = subject_managements.where(subject_id: subject_id).pluck(:id)
      end
      assignments = get_assignments(params[:type], subject_id, subject_filter)
      assignment_title_filter = params[:assignment_title]
      if assignment_title_filter.present?
        assignment_title_filter = params[:assignment_title].downcase
        assignments = assignments.where("LOWER(title) LIKE ?", "%#{assignment_title_filter}%")
      end

      # if assignments.present?

        @assignment_count = assignments.count
        render json: {
          assignments: BxBlockLandingpage2::StudentPageAssignmentSerializer.new(assignments, serialization_options).serializable_hash, all_count: @assignment_count,   completed_assignment_count: completed_assignment_count(subject_filter, params[:type]),  pending_assignment_count: pending_assignment_count(subject_filter, params[:type])
        }, status: :ok
      # else
      #   render json: { error: 'No assignment found.' }, status: :not_found
      # end
    end

    def assignment_ebook_download
      assignment = BxBlockCatalogue::Assignment.find_by(id: params[:assignment_id])
      ebook = BxBlockBulkUploading::Ebook.find_by(id: params[:ebook_id])
      if assignment.present?
          @account.student_assignments.find_or_create_by(assignment_id: assignment.id, assignment_download: true)
        render json: {data: {message: 'Assignment  is download'} }, status: :ok
      elsif ebook.present? && @account.role.name == "Teacher" 
        @account.student_assignments.find_or_create_by(ebook_id: ebook.id, ebook_download: true, downloaded_date: Date.today)
        render json: {data: {message: 'Ebook is download'} }, status: :ok
      else
        render json: {data: {error: 'Data is not available'} }, status: :not_found
      end
    end

    def mark_as_complete_assignment
      assignment = BxBlockCatalogue::Assignment.find_by(id: params['assignments_id'])
      if assignment.present?
          @account.student_assignments.where(assignment_id: assignment.id).update(mark_as_complete: true)
        render json: {data: {message: 'Assignment  is completed'} }, status: :ok
      else
        render json: {data: {error: 'Assignment not found'} }, status: :not_found
      end
    end

    def mark_ebook_completed
      ebook = BxBlockBulkUploading::Ebook.find_by(id: params['ebook_id'])
      if ebook.present?
        @account.student_assignments.where(ebook_id: ebook.id).update(mark_as_complete_ebook: true)
        render json: {data: {message: 'Ebook is completed'} }, status: :ok
      else
        render json: {data: {error: 'Ebook not found'} }, status: :not_found
      end
    end

    private

    def get_assignments(type, subject_id, subject_filter)
      downloaded_assignment_ids = @student.student_assignments.pluck(:assignment_id)
      assignments = BxBlockCatalogue::Assignment.where(id: downloaded_assignment_ids)
      @assginment_count = assignments.count

      if type.present?
        completed = (type == "completed")
        assignment_ids = @student.student_assignments.where(mark_as_complete: completed).pluck(:assignment_id)
        assignments = assignments.where(id: assignment_ids)
      end

      if subject_filter.present?
        assignments =  assignments.where(subject_id: subject_id)
        assignments.page(params[:page]).per(params[:per_page])
      else
        assignments.page(params[:page]).per(params[:per_page])
      end
    end


    def pending_assignment_count(subject_filter, type)
      if subject_filter.present? && (type == "pending")
        @assignment_count
      else
        @student.student_assignments.where(mark_as_complete: false).count
      end
    end

    def completed_assignment_count(subject_filter, type)
      if subject_filter.present? && (type == "completed")
        @assignment_count
      else
        @student.student_assignments.where(mark_as_complete: true).count
      end
    end


    def authenticate_pin(pin)
      student = AccountBlock::Account.find_by(id: @token.id)
      pin == student.pin
    end

    def current_user
      @account = AccountBlock::Account.find_by(id: @token.id)
    end

		def serialization_options
			{ params: { host: request.protocol + request.host_with_port , current_user_id: current_user.id} }
		end

  end
end

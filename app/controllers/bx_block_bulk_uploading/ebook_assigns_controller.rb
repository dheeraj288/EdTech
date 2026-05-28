module BxBlockBulkUploading
  class EbookAssignsController < ApplicationController

		before_action :validate_json_web_token
		before_action :current_user

		def ebook_assign
			book_id = params[:ebook_id]
			student_ids = params[:student_ids]
			ebook = BxBlockBulkUploading::Ebook.find_by(id: params[:ebook_id])
		
			student_ids.each do |student_id|
				student = AccountBlock::Account.find(student_id)
				school_class_id = student.school_class_id
				class_division_id = student.class_division_id
				school_id = student.school_id
				
				unless BxBlockBulkUploading::EbookAllotment.exists?(ebook_id: book_id, student_id: student_id)
					BxBlockBulkUploading::EbookAllotment.create!(
						account_id: @token.id,
						student_id: student_id,
						ebook_id: book_id,
						alloted_date: Date.today,
						school_class_id: school_class_id,
						class_division_id: class_division_id,
						school_id: school_id,
						ebook_class_id: ebook.school_class_id,
						is_assigned_ebook: true
					)
				end
			end
			
			render json: { message: "Book assigned successfully to #{student_ids.length} students" }, status: :ok
		end

		def purchased_ebooks
			type = params[:type]
			if authorized_user?
				all_purchased_books
				render_response_for_ebooks(type)
			else
				render_unauthorized_user
			end
		end

		def purchased_assigned_ebooks
		    type = params[:type]
		    if authorized_user?
			  initialize_data
			  render_response(type)
		    else
			  render_unauthorized_user
		    end
    end

    def mark_ebook_completion
      ebook = BxBlockBulkUploading::Ebook.find_by(id: params['ebook_id'])
      if ebook.present?
        BxBlockBulkUploading::MarkEbookCompletion.create(account_id: @account&.id, ebook_id: ebook&.id)
        render json: {data: {message: 'Ebook is completed'} }, status: :ok
      else
        render json: {data: {error: 'Ebook not found'} }, status: :not_found
      end
    end

	private

		def all_purchased_books
			# @school = current_user.school
            @school_class = fetch_school_class
			@subjects_for_purchased = fetch_subjects.pluck(:subject_name)
			@purchased_ebook_ids = fetch_purchased_ebook_ids
			@purchased_ebooks = fetch_purchased_ebooks
			@purchased_completed_ebook_ids = fetch_purchased_completed_ebook_ids
			@purchased_completed_ebooks = fetch_purchased_completed_ebooks
			@purchased_pending_ebooks = fetch_purchased_pending_ebooks
		end

		def render_response_for_ebooks(type)
			case type
			when 'Completed'
				render_purchased_completed_ebooks_response
			when 'Pending'
				render_purchased_pending_ebooks_response
			else
				render_purchased_all_ebooks_response
			end
		end

	def initialize_data
      @subjects = fetch_subjects.pluck(:subject_name)
      @ebook_ids = fetch_ebook_ids
      @ebooks = fetch_ebooks
      @completed_ebook_ids = fetch_completed_ebook_ids
      @completed_ebooks = fetch_completed_ebooks
      @pending_ebooks = fetch_pending_ebooks
    end

    def render_response(type)
      case type
      when 'Completed'
        render_completed_ebooks_response
      when 'Pending'
        render_pending_ebooks_response
      else
        render_all_ebooks_response
      end
    end

    	def render_purchased_completed_ebooks_response
      	  if @purchased_completed_ebooks.present?
             render json: { completed_ebooks: serialize_ebooks(@purchased_completed_ebooks), completed_ebooks_count: @purchased_completed_ebooks&.total_count }
          else
             render json: { completed_ebooks: [], completed_ebooks_count: 0 }
          end
        end

        def render_purchased_pending_ebooks_response
          if @purchased_pending_ebooks.present?
            render json: { pending_ebooks: serialize_ebooks(@purchased_pending_ebooks), pending_ebooks_count: @purchased_pending_ebooks&.total_count }
          else
        	render json: { pending_ebooks: [], pending_ebooks_count: 0 }
      	  end
        end

        def render_purchased_all_ebooks_response
        	if @purchased_ebooks.present?
        	  render json: {
          	  ebooks: serialize_ebooks(@purchased_ebooks),
              ebooks_count: @purchased_ebooks&.total_count,
              completed_ebooks_count: @purchased_completed_ebooks&.total_count || 0,
              pending_ebooks_count: @purchased_pending_ebooks&.total_count || 0,
              school_class: @school_class,
              subjects: @subjects_for_purchased
            }
            else
        	  render json: {
              ebooks: [],
              ebooks_count: 0,
              completed_ebooks_count: @purchased_completed_ebooks&.total_count || 0,
              pending_ebooks_count: @purchased_pending_ebooks&.total_count || 0,
              school_class: @school_class,
              subjects: @subjects_for_purchased
        	}
            end
        end

		def fetch_school_class
          # BxBlockCategories::SchoolClass.where(school_id: @school&.id).pluck(:class_number).sort
         (1..12).to_a
    	end

    	def fetch_subjects
    		BxBlockCatalogue::Subject.all.map { |c| { id: c&.id, subject_name: c&.subject_name } }
    	end

    	def fetch_purchased_ebook_ids
          ebook_ids = BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @account.id, status: 'placed').pluck(:ebook_id).uniq.compact.sort
          deleted_ebooks = BxBlockBulkUploading::RemoveBook.where(account_id: @account, previously_downloaded_status: true).pluck(:ebook_id).uniq.compact.sort

          ebook_ids - deleted_ebooks
        end

    	def fetch_purchased_ebooks
    		ebooks = BxBlockBulkUploading::Ebook.where(id: @purchased_ebook_ids) if @purchased_ebook_ids.present?
    	    ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
    	    ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
    	    ebooks&.page(params[:page])&.per(params[:per_page])
    	end

    	def fetch_purchased_completed_ebooks
      		complete_ebook_ids = fetch_purchased_completed_ebook_ids
      		ebooks = BxBlockBulkUploading::Ebook.where(id: complete_ebook_ids) if complete_ebook_ids.present?
      		ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
      		ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      		ebooks&.page(params[:page])&.per(params[:per_page])
    	end

    	def fetch_purchased_completed_ebook_ids
    		if @account.present?
              # @account.student_assignments.where(ebook_id: @purchased_ebook_ids, mark_as_complete_ebook: true).uniq.compact.sort
              BxBlockBulkUploading::MarkEbookCompletion.where(account_id: @account.id, ebook_id: @purchased_ebook_ids).pluck(:ebook_id).uniq.compact.sort
            else
              []
            end
    	end

    	def fetch_purchased_pending_ebooks
    		pending_ebook_ids = fetch_purchased_pending_ebook_ids
      		ebooks = BxBlockBulkUploading::Ebook.where(id: pending_ebook_ids) if pending_ebook_ids.present?
      		ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
      		ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      		ebooks&.page(params[:page])&.per(params[:per_page])
    	end

    	def fetch_purchased_pending_ebook_ids
            @purchased_ebook_ids ||= []
            @purchased_completed_ebook_ids ||= []
    	  # if @purchased_ebook_ids.present? && @purchased_completed_ebook_ids.present?
            (@purchased_ebook_ids - @purchased_completed_ebook_ids).uniq.compact.sort
          # else
          #   []
          #  end
    	end

    	def authorized_user?
      		current_user.present? && current_user.role.name == "Student"
    	end

    	def render_unauthorized_user
      		render json: { message: "Invalid User!" }, status: :unprocessable_entity
    	end

    	def current_user
      		@account ||= AccountBlock::Account.find_by(id: @token.id)
    	end

    	def serialize_ebooks(ebooks)
      		EbookSerializer.new(ebooks, serialization_options).serializable_hash
    	end

    	def serialization_options
      		{ params: { host: request.protocol + request.host_with_port, current_user_id: current_user.id } }
    	end

    def render_completed_ebooks_response
      if @completed_ebooks.present?
        render json: { completed_ebooks: serialize_ebooks(@completed_ebooks), completed_ebooks_count: @completed_ebooks&.total_count }
      else
        render json: { completed_ebooks: [], completed_ebooks_count: 0 }
      end
    end

    def render_pending_ebooks_response
      if @pending_ebooks.present?
        render json: { pending_ebooks: serialize_ebooks(@pending_ebooks), pending_ebooks_count: @pending_ebooks&.total_count }
      else
        render json: { pending_ebooks: [], pending_ebooks_count: 0 }
      end
    end

    def render_all_ebooks_response
      if @ebooks.present?
        render json: {
          ebooks: serialize_ebooks(@ebooks),
          ebooks_count: @ebooks&.total_count,
          completed_ebooks_count: @completed_ebooks&.total_count || 0,
          pending_ebooks_count: @pending_ebooks&.total_count || 0,
          subjects: @subjects
        }
      else
        render json: {
          ebooks: [],
          ebooks_count: 0,
          completed_ebooks_count: @completed_ebooks&.total_count || 0,
          pending_ebooks_count: @pending_ebooks&.total_count || 0,
          subjects: @subjects
        }
      end
    end

    def fetch_ebook_ids
      ebook_ids = BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @account.id, status: 'placed').pluck(:ebook_id)
      assigned_ebooks = BxBlockBulkUploading::EbookAllotment.where(student_id: @account.id, ebook_id: ebook_ids).pluck(:ebook_id).uniq.compact.sort
      deleted_ebooks = BxBlockBulkUploading::RemoveBook.where(account_id: @account).where(previously_downloaded_status: true).pluck(:ebook_id).uniq.compact.sort
      assigned_ebooks - deleted_ebooks
    end

    def fetch_ebooks
    	ebooks = BxBlockBulkUploading::Ebook.where(id: @ebook_ids) if @ebook_ids.present?
    	ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
    	ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def fetch_completed_ebooks
      ebooks = BxBlockBulkUploading::Ebook.where(id: @completed_ebook_ids) if @completed_ebook_ids.present?
      ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def fetch_pending_ebooks
      pending_ebook_ids = fetch_pending_ebook_ids
      ebooks = BxBlockBulkUploading::Ebook.where(id: pending_ebook_ids) if pending_ebook_ids.present?
      ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def fetch_completed_ebook_ids
      if @account.present?
        # @account.student_assignments.where(ebook_id: @ebook_ids, mark_as_complete_ebook: true).uniq.compact.sort
        BxBlockBulkUploading::MarkEbookCompletion.where(account_id: @account.id, ebook_id: @ebook_ids).pluck(:ebook_id).uniq.compact.sort
      else
        []
      end
    end

    def fetch_pending_ebook_ids
        @ebook_ids ||= []
        @completed_ebook_ids ||= []
      # if @ebook_ids.present? && @completed_ebook_ids.present?
        (@ebook_ids - @completed_ebook_ids).uniq.compact.sort
      # else
      #   []
      # end
    end
  end
end

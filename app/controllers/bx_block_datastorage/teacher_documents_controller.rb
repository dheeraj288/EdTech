module BxBlockDatastorage
	class TeacherDocumentsController < ApplicationController
    before_action :current_user

    def downloaded_ebooks
      type = params[:type]
    	if authorized_user?
        initialize_data
        render_response(type)
      else
        render_unauthorized_user
      end
    end

    private

    def initialize_data
      @school = current_user.school
      @school_class = fetch_school_class
      @subjects = fetch_subjects.pluck(:subject_name)
      @ebook_ids = fetch_ebook_ids
      @ebooks = fetch_ebooks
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
          school_class: @school_class, 
          subjects: @subjects 
        }
      else
        render json: { 
          ebooks: [], 
          ebooks_count: 0, 
          completed_ebooks_count: @completed_ebooks&.total_count || 0, 
          pending_ebooks_count: @pending_ebooks&.total_count || 0, 
          school_class: @school_class, 
          subjects: @subjects 
        }
      end
    end

    def fetch_school_class
      BxBlockCategories::SchoolClass.where(school_id: @school&.id).pluck(:class_number).sort
    end

    def fetch_subjects
    	BxBlockCatalogue::Subject.all.map { |c| { id: c&.id, subject_name: c&.subject_name } }
    end

    # def find_class_id(search_class)
    #   @school&.school_classes&.find_by(class_number: search_class)&.id
    # end

    def fetch_ebook_ids
      BxBlockCatalogue::StudentAssignment.where(account_id: @account.id, ebook_download: true).pluck(:ebook_id).uniq.compact.sort
    end

    def fetch_completed_ebook_ids
      BxBlockCatalogue::StudentAssignment.where(account_id: @account.id, mark_as_complete_ebook: true).pluck(:ebook_id).uniq.compact.sort
    end

    def fetch_pending_ebook_ids
      BxBlockCatalogue::StudentAssignment.where(account_id: @account.id, mark_as_complete_ebook: false).pluck(:ebook_id).uniq.compact.sort
    end

    def fetch_ebooks
    	ebooks = BxBlockBulkUploading::Ebook.where(id: @ebook_ids) if @ebook_ids.present?
    	ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
    	ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
    	ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def fetch_completed_ebooks
      complete_ebook_ids = fetch_completed_ebook_ids
      ebooks = BxBlockBulkUploading::Ebook.where(id: complete_ebook_ids) if complete_ebook_ids.present?
      ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
      ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def fetch_pending_ebooks
      pending_ebook_ids = fetch_pending_ebook_ids
      ebooks = BxBlockBulkUploading::Ebook.where(id: pending_ebook_ids) if pending_ebook_ids.present?
      ebooks = ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
      ebooks = ebooks&.where(subject: params[:subject]) if params[:subject].present?
      ebooks&.page(params[:page])&.per(params[:per_page])
    end

    def serialize_ebooks(ebooks)
      EbookSerializer.new(ebooks, serialization_options).serializable_hash
    end

    def authorized_user?
      current_user.present? && current_user.role.name == "Teacher"
    end

    def render_unauthorized_user
      render json: { message: "Invalid User!" }, status: :unprocessable_entity
    end

    def current_user
      @account ||= AccountBlock::Account.find_by(id: @token.id)
    end

    def serialization_options
      { params: { host: request.protocol + request.host_with_port, current_user_id: current_user.id } }
    end
  end
end
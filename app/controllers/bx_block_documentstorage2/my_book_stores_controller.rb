
module BxBlockDocumentstorage2
	class MyBookStoresController < ApplicationController
    PUBLISHER_CONDITION = ->(publication_house_name) { ['bx_block_bulk_uploading_ebooks.publisher = ?', publication_house_name] }

    def show_bundle
      @class_division = current_user&.class_division
      @class = @class_division.school_class if @class_division.present?


        bundles = if @class.present?
                    @class.class_divisions.flat_map(&:bundle_managements)
                  else
                    []
                  end
        bundles = bundles.select {|bundle| bundle.published}

       paginated_bundles = Kaminari.paginate_array(bundles).page(params[:page] || 1).per(params[:per_page] || 10)
      
      render json: serialize_bundles(paginated_bundles)
    end

    def show_subject_folders
      subjects = BxBlockCatalogue::Subject.distinct
      subjects_with_count = BxBlockBulkUploading::Ebook.where(published:true).group(:subject).count

      final_subject_with_count = subjects.map do |subject|
        
        {
          subject_name: subject.subject_name,
          ebook_count: subjects_with_count[subject.subject_name] || 0
        }.merge(subject.image.attached? ? { folder_image: [url_for(subject.image)] } : { folder_image:[] })
      end

      if params[:subject].present?
        final_subject_with_count = final_subject_with_count.select{|subjects_with_count| subjects_with_count[:subject_name] == params[:subject] }
      end

      final_subject_with_count = Kaminari.paginate_array(final_subject_with_count).page(params[:page]).per(params[:per_page])

      render json: { data: final_subject_with_count }, status: :ok
    end

    def show_folder_ebooks
      account = AccountBlock::Account.find_by(id: @token.id)
      @ebooks = BxBlockBulkUploading::Ebook.where(published:true).page(params[:page]).per(params[:per_page])
      @ebooks = @ebooks&.where(school_class_id: params[:school_class]) if params[:school_class].present?
      @ebooks = @ebooks&.where(board: params[:board]) if params[:board].present?

      if params[:subject].present?
        @ebooks = @ebooks.where(subject: params[:subject])
      end

      if params[:search_term].present?
        search_term = params[:search_term].downcase
        @ebooks = @ebooks.where("LOWER(title) LIKE ? OR LOWER(author) LIKE ?", "%#{search_term}%", "%#{search_term}%")
      end

      if @ebooks.any?
        ebooks_collection = @ebooks.map do |ebook|
          {
            id: ebook.id,
            title: ebook.title,
            author: ebook.author,
            price: ebook.price,
            subject: ebook.subject,
            cover_image_url: ebook.images.map { |image| url_for(image) }
          }
        end
        if account.role.name == "Student"
          assigned_ebooks = BxBlockBulkUploading::EbookAllotment.where(student_id: account.id).includes(:ebook)
          unique_ebook_ids = assigned_ebooks.pluck(:ebook_id).uniq

          ebooks_collection.each do |ebook|
            ebook[:assigned] = unique_ebook_ids.include?(ebook[:id])
          end
        end
      end

      school_classes = (1..12).to_a
      board_names = BxBlockBulkUploading::Ebook.all.pluck(:board).uniq
      render json: { all_data: ebooks_collection || [] , class: school_classes, board: board_names }, status: :ok
    end

    def show_all_ebooks_for_teacher
      @all_ebooks = BxBlockBulkUploading::Ebook.where(published:true).page(params[:page]).per(params[:per_page])
      all_subjects = BxBlockCatalogue::Subject.distinct.pluck(:subject_name)

      if params[:subject].present?
        @all_ebooks = @all_ebooks.where(subject: params[:subject])
      end

      if params[:search_term].present?
        search_term = params[:search_term].downcase
        @all_ebooks = @all_ebooks.where("LOWER(author) LIKE ? OR LOWER(title) LIKE ?", "%#{search_term}%", "%#{search_term}%")
      end

      if @all_ebooks.any?
        ebooks = @all_ebooks.map do |ebook|
          {
            id: ebook.id,
            title: ebook.title,
            author: ebook.author,
            price: ebook.price,
            subject: ebook.subject,
            cover_image_url: ebook.images.map { |image| url_for(image) }
          }
        end
      end

      render json: { all_data: ebooks || [], subjects: all_subjects }
    end

    def show_ebooks
      account = AccountBlock::Account.find_by(id: @token.id)
      @collections = BxBlockBulkUploading::Ebook.all.page(params[:page]).per(params[:per_page])
    
      if params[:subject].present?
        @collections = @collections.where(subject: params[:subject])
      end
    
      if params[:search_term].present?
        search_term = params[:search_term].downcase
        @collections = @collections.where("LOWER(title) LIKE ? OR LOWER(author) LIKE ?", "%#{search_term}%", "%#{search_term}%")
      end
    
      if @collections.any?
        ebooks_data = @collections.map do |ebook|
          {
            id: ebook.id,
            title: ebook.title,
            author: ebook.author,
            price: ebook.price,
            subject: ebook.subject,
            cover_image_url: ebook.images.map { |image| url_for(image) }
          }
        end
    
        if account.role.name == "Student"
          ebooks_allotted_to_student = BxBlockBulkUploading::EbookAllotment.where(student_id: account.id).includes(:ebook)
          unique_alloted_ebook_ids = ebooks_allotted_to_student.pluck(:ebook_id).uniq
    
          ebooks_data.each do |ebook|
            ebook[:assigned] = unique_alloted_ebook_ids.include?(ebook[:id])
          end
        end
      end
        subjects = BxBlockCatalogue::Subject.all
        subjects_data = subjects.map { |subject| { id: subject.id, name: subject.subject_name } }
        unique_subjects = subjects_data.uniq { |subject| subject[:name] }
        render json: { all_data: ebooks_data || [] , subject: unique_subjects  }, status: :ok
    end

    def show_one_book_details
      @ebook = BxBlockBulkUploading::Ebook.find(params[:id])
      account = AccountBlock::Account.find_by(id: @token.id)
      if account.role.name == 'Publisher'
        render json: BxBlockDocumentstorage2::EbookSerializer.new(@ebook, serialization_options(false)).serializable_hash.merge(stats: book_stats(@ebook)), status: :ok
      else
          purchased_ebook_ids = BxBlockOrderManagement::Order.joins(:order_items).where(account_id: account.id, status: 'placed').pluck(:ebook_id).uniq.compact.sort
          deleted_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: account.id, previously_downloaded_status:true).pluck(:ebook_id)
          status =   if purchased_ebook_ids.include?(@ebook.id)
                       deleted_ebook_ids.include?(@ebook.id)
                     else
                       true
                     end
          render json: BxBlockBulkUploading::EbookSerializer.new(@ebook, serialization_options(status)).serializable_hash, status: :ok
      end
    end

    def show_one_bundle_details
      bundle = BxBlockBulkUploading::BundleManagement.find(params[:id])
      render json: serialize_one_bundle(bundle)
    end

    private

    def serialize_one_bundle(bundle)
      {
        id: bundle.id,
        title: bundle.title,
        description: bundle.description,
        total_price: bundle.ebooks.sum(:price),
        books_count:bundle.ebooks.count,
        board: bundle.board,
        class: bundle&.class_division&.school_class&.class_number,
        ebooks: bundle.ebooks.map { |ebook| ebook.title },
        cover_images: bundle.cover_images.map { |image| url_for(image) },
        tag: bundle.tag
      }
    end

    def serialize_bundles(bundles)
      bundle_data = bundles.map do |bundle|
        {
          id: bundle.id,
          title: bundle.title,
          board: bundle.board,
          description: bundle.description,
          class: bundle&.class_division&.school_class&.class_number,
          total_books_count: bundle.ebooks.count,
          ebooks: bundle.ebooks.map {|book| book.title},
          total_price: bundle.ebooks.sum(:price),
          cover_images: bundle.cover_images.map { |image| url_for(image) },
          tag: bundle.tag
        }
      end
      {
        bundles: bundle_data,
        total_bundle_count: bundles.count
      }
      end

    def current_user
      @account = AccountBlock::Account.find_by(id: @token.id)
    end


		def serialization_options(status)
			{ params: { host: request.protocol + request.host_with_port , current_user_id: current_user.id, ebook_purchased_status: status} }
		end

    def book_stats(book)
      return unless book
      total_sold = calculate_total_books_sold(book)
      total_revenue = calculate_revenue_generated(book)

      {
        total_books_sold: total_sold,
        total_revenue: total_revenue
      }


    end

    def calculate_revenue_generated(ebook)
        data = BxBlockOrderManagement::OrderItem.joins(:order)
        .joins('INNER JOIN bx_block_bulk_uploading_ebooks ON bx_block_bulk_uploading_ebooks.id = order_items.ebook_id')
        .where('bx_block_bulk_uploading_ebooks.id = ?', ebook.id)

        query = data.where('order_items.created_at BETWEEN ? AND ?', 1.week.ago, Time.current)

        weekly_revenue_generated = query.sum('bx_block_bulk_uploading_ebooks.price * (1 - CAST(bx_block_bulk_uploading_ebooks.commission_percentage AS NUMERIC )/ 100.0)')

        total_revenue_generated = data.sum('bx_block_bulk_uploading_ebooks.price * (1 - CAST(bx_block_bulk_uploading_ebooks.commission_percentage AS NUMERIC )/ 100.0)')

        {
         total_revenue_generated: total_revenue_generated,
         weekly_revenue_generated: weekly_revenue_generated
        }
    end

    def calculate_total_books_sold(ebook)
      data = BxBlockOrderManagement::OrderItem.joins(:order)
        .joins('INNER JOIN bx_block_bulk_uploading_ebooks ON bx_block_bulk_uploading_ebooks.id = order_items.ebook_id')
        .where('bx_block_bulk_uploading_ebooks.id = ?', ebook.id)

      query = data.where('order_items.created_at BETWEEN ? AND ?', 1.week.ago, Time.current)

      data = data.count
      query = query.count

        {
          total_books_sold: data,
          weekly_books_sold: query
        }
    end
  end
end
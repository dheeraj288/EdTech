ActiveAdmin.register BxBlockBulkUploading::BundleManagement, as: "BundleManagement" do
  permit_params :class_division_id, :title, :description, :total_pricing, :board, :school_class_id, :tag, :published,:number_of_ebooks, cover_images: [], ebook_ids: []
    filter :class_division_id  
    menu false
    member_action :publish, method: :put do
      @bundle_management = BxBlockBulkUploading::BundleManagement.find(params[:id])
      @bundle_management.update(published: true)
      if @bundle_management.save
        redirect_to admin_class_division_path(@bundle_management.class_division_id), notice: 'Bundle was successfully Published.'
      else
        redirect_to admin_class_division_path(@bundle_management.class_division_id), notice: 'Bundle was not Published.'
      end

    end

   controller do
    def new
      @bundle_management = BxBlockBulkUploading::BundleManagement.new(class_division_id: params[:class_division_id])
      super
    end

    def edit
      @bundle_management = BxBlockBulkUploading::BundleManagement.find(params[:id])
      super
    end

     def create
      @bundle_management = BxBlockBulkUploading::BundleManagement.new(permitted_params[:bundle_management])
      create! do |success, failure|
        success.html {redirect_to admin_class_division_path(@bundle_management.class_division_id)}
        failure.html do
          @class_division_id = @bundle_management.class_division_id
          render :new
        end
      end
    end

    def update
      @bundle_management = BxBlockBulkUploading::BundleManagement.find(params[:id])
      if @bundle_management.update(permitted_params[:bundle_management])
        redirect_to admin_class_division_path(@bundle_management.class_division_id), notice: 'Bundle Management was successfully updated.'
      else
        render :edit
      end
    end

    def destroy 
      @bundle_management = BxBlockBulkUploading::BundleManagement.find(params[:id])
      class_division_id = @bundle_management.class_division_id
      if @bundle_management.destroy
        redirect_to admin_class_division_path(class_division_id), notice: "Bundle deleted successfully"
      else
        redirect_to admin_class_division_path(class_division_id), notice: "There was error deleting the bundle"
      end
    end

  end

  form do |f|
    class_division_id = params[:class_division_id] || f.object.class_division_id
    f.inputs do
      f.input :title
      f.input :description
      f.input :total_pricing, label: 'Revised Total Pricing', input_html: { readonly: true, value: f.object.calculate_revised_price }
      f.input :board, as: :select, collection: BxBlockCategories::School.distinct.pluck(:board), include_blank: true
      # class_division_id = params[:class_division_id] || f.object.class_division_id
      f.input :class_division_id, as: :hidden, input_html: { value: class_division_id}
      if class_division_id
        class_division = BxBlockCategories::ClassDivision.find_by(id: class_division_id)
        f.input :school_class_id, as: :hidden, input_html: {value: class_division.school_class_id}
        class_division.subjects.each do |subject|
          f.input :ebook_ids, label: "Ebooks for #{subject.subject_name}", as: :select, multiple: true, collection: BxBlockBulkUploading::Ebook.where(subject: subject.subject_name, published: true).pluck(:title, :id)
        end
      else
        f.input :ebooks, as: :select, multiple: true, collection: BxBlockBulkUploading::Ebook.pluck(:title, :id)
      end
      f.input :cover_images, as: :file, input_html: { multiple: true }
      f.input :tag
    end
    f.actions do
      f.action :submit
      # f.cancel_link(admin_class_division_path(class_division_id))
      f.cancel_link(admin_class_division_path(class_division_id)) if class_division_id.present?

    end
  end
end

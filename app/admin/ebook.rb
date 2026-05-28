require 'pdf/reader'
require 'open-uri'
ActiveAdmin.register BxBlockBulkUploading::Ebook, as: "Ebook" do
  menu parent: ["Books Library"], priority: 1
  
  permit_params :title, :author, :size, :pages, :edition, :publisher, :publication_date, :formats_available, :language, :description, :price, :commission_percentage, :board, :school_class_id, :subject, :excel_file, :pdf, images: []

  actions :all, :except => [:destroy]
  config.remove_action_item(:edit)

  collection_action :download_sample_excel, method: :get
  member_action :download_error_excel, method: :get
  current_year = Time.now.year

  filter :school_class_id, as: :select, collection: (1..12).to_a, label: "Class"
  # filter :board, as: :select, collection: BxBlockCategories::School.distinct.pluck(:board), label: "Board"
  filter :subject

  index do
    selectable_column
    id_column
    column :title
    column :author
    column :edition
    column :price
    column :created_at
    column :published
    column "Actions" do |ebook|
      links = []
      space = "&nbsp;".html_safe
  
      links << link_to("View", admin_ebook_path(ebook), class: "view-link")
      links << space

      unless params[:scope] == 'published' || ebook.published
        links << link_to("Edit", edit_admin_ebook_path(ebook), class: "edit-link")
        links << space

        links << link_to("Delete", delete_admin_ebook_path(ebook), method: :delete, data: { confirm: 'Are you sure you want to delete this ebook?' }, class: "delete-link", style: "color: red;")
        links << space

        links << link_to("Publish", publish_admin_ebook_path(ebook), method: :put, data: { confirm: 'Are you sure you want to publish this ebook? If you publish this ebook, then you cannot edit this ebook' }, class: "publish-link", style: "color: green;")
        links << space
      end
      links.join(" ").html_safe
    end
    # actions
  end

  scope :ebooks, default: true do |ebooks|
    ebooks.where(archived: false, published: false)
  end

  scope :published_ebooks, default: false do |ebooks|
    ebooks.where(archived: false, published: true)
  end

  show do
    attributes_table do
      row :title
      row :author
      row :size do |ebook|
        if ebook.pdf.attached?
          pdf_size = ebook.pdf.blob.byte_size
          "PDF Size: #{number_to_human_size(pdf_size)}"
        else
          "No PDF available."
        end
      end
      row :pages do |ebook|
        if ebook.pdf.attached?
          begin
            pdf_data = ebook.pdf.download.force_encoding('BINARY')
            pdf_info = PDF::Reader.new(StringIO.new(pdf_data))
            "Pages: #{pdf_info.pages.count}"
          rescue PDF::Reader::MalformedPDFError => e
            "Error reading PDF: #{e.message}"
          end
        else
          "No PDF available."
        end
      end
      row :edition
      row :publisher
      row :publication_date
      row :formats_available
      row :language
      row :description
      row :price
      row :commission_percentage
      row :board
      row :school_class_id
      row :subject
      row :published
      row :pdf do |ebook|
        if ebook.pdf.attached?
          iframe(src: rails_blob_path(ebook.pdf, only_path: true), width: "100%", height: "600px", frameborder: "0")
        else
          "No PDF available"
        end
      end
      row 'Images' do |ebook|
        if ebook.images.attached?
          ul do
            ebook.images.each do |image|
              li do
                image_tag(rails_blob_path(image, only_path: true), height: '100')
              end
            end
          end
        else
          'No images'
        end
      end
    end
    active_admin_comments
  end 
  
  form do |f|
    f.inputs "Ebook Details" do
      f.input :title
      f.input :author
      f.input :edition
      publisher = AccountBlock::Account.joins(:role).where(roles: {name: "Publisher"})
      f.input :publisher, as: :select, collection: publisher.distinct.pluck(:publication_house_name),include_blank: false
      f.input :publication_date,  as: :date_select,
                                  start_year: current_year,
                                  end_year: current_year - 100,
                                  order: [:day, :month, :year],
                                  include_blank: false
      f.input :formats_available
      f.input :language
      f.input :description
      f.input :price
      f.input :commission_percentage
      f.input :board, as: :select, collection: BxBlockCategories::School.distinct.pluck(:board), include_blank: false
      f.input :school_class_id, as: :select, collection: 1..12, include_blank: false
      f.input :subject, as: :select, collection: BxBlockCatalogue::Subject.distinct.pluck(:subject_name), include_blank: false
      f.input :pdf, as: :file, hint: f.object.pdf.attached? ? link_to('View PDF', url_for(f.object.pdf), target: '_blank') : content_tag(:span, 'No PDF available!'), direct_upload: true
      f.input :images, as: :file, input_html: { multiple: true, direct_upload: true }
      if f.object.images.attached?
        div class: 'image-preview-links' do
          f.object.images.each do |image|
            div class: 'image-preview-link' do
              link_to 'Preview Image', url_for(image), target: '_blank'
            end
          end
        end
      end
     
    end
    f.actions
  end
  
  member_action :delete, method: :delete do
    ebook = BxBlockBulkUploading::Ebook.find(params[:id])
    ebook.destroy
    redirect_to admin_ebooks_path, notice: "Ebook deleted successfully."
  end

  member_action :publish, method: :put do
    ebook = BxBlockBulkUploading::Ebook.find(params[:id])

    if ebook.pdf.attached? && ebook.images.attached?
      ebook.update(published: true)
      redirect_to admin_ebooks_path(scope: :published_ebooks), notice: "Ebook published successfully."
    else
      redirect_back(fallback_location: admin_ebook_path(ebook), alert: "Cannot publish ebook due to absence of PDF and images.")
      return
    end
  end

  action_item :only => :index do
    link_to 'Upload Excel', :action => 'upload_excel'
  end
  action_item :only => :index do
    link_to 'Download Sample', :action => 'download_sample'
  end

  collection_action :upload_excel do
    render 'admin/ebooks/upload_excel'
  end

  collection_action :download_sample do
    send_file Rails.root.join('public/sample', 'sample1.xlsx'),
              filename: 'sample_ebook_template.xlsx',
              type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
  end

  collection_action :import_excel, method: :post do
    
    if params[:ebook] && params[:ebook][:excel_file].present?
      excel_file = params[:ebook][:excel_file]
      if excel_file.original_filename.match(/\.(xlsx|xls)\z/)
        file = params[:ebook][:excel_file].tempfile
        # excel = Roo::Excelx.new(file.path)
        begin
          excel = Roo::Excelx.new(file.path)
        rescue StandardError
          flash[:error] = 'Error opening the Excel file. Please ensure it is a valid Excel file.'
          return redirect_to :action => :index
        end
        success_count = 0
        error_count = 0

        if excel&.last_row.to_i < 5
          flash[:error] = 'Excel file is blank or does not contain data.'
          return redirect_to :action => :index
        end

        (5..excel.last_row).each do |row_number|
          title = excel.cell(row_number, 1)
          author = excel.cell(row_number, 2)
          edition = excel.cell(row_number, 3)
          publisher = excel.cell(row_number, 4)
          publication_date = excel.cell(row_number, 5)
          formats_available = excel.cell(row_number, 6)
          language = excel.cell(row_number, 7)
          description = excel.cell(row_number, 8)
          price = excel.cell(row_number, 9)
          commission_percentage = (excel.cell(row_number, 10).to_f * 100).to_s + '%'
          board = excel.cell(row_number, 11)
          school_class_id = excel.cell(row_number, 12).to_i
          subject = excel.cell(row_number, 13)

          ebook = BxBlockBulkUploading::Ebook.new(title: title, author: author, edition: edition, publisher: publisher, publication_date: publication_date, formats_available: formats_available, language: language, description: description, price: price, commission_percentage: commission_percentage, board: board, school_class_id: school_class_id, subject: subject)

          if ebook.valid?
            ebook.save
            success_count += 1
            flash[:notice] = "#{success_count} ebooks imported successfully."
          else
            ebook.delete
            error_count += 1
             flash[:alert] = "#{error_count} ebooks failed to import due to failed validation or missing required column."
          end
        end
      else
        flash[:error] = 'Please upload a valid Excel file (.xlsx or .xls).'
      end
    else
      flash[:alert] = "No file selected for import."
    end
    redirect_to :action => :index
  end
end

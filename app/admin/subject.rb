ActiveAdmin.register BxBlockCatalogue::Subject, as: "Subject" do
  permit_params :id, :subject_name, :image

  filter :subject_name
  index do
    selectable_column
    id_column
    column :subject_name
    column :image do |t|
      if t.image.attached?
        link_to("View", rails_blob_path(t.image, disposition: "attachment"))
      else
        "No image attached"
      end
    end
    actions
  end

  form do |f|
    f.semantic_errors(*f.object.errors.keys)
    f.inputs do
      f.input :subject_name
      f.input :image, as: :file, input_html: { multiple: false, direct_upload: true, accept: 'image/png, image/jpeg, image/jpg'}
    end
      f.actions
  end

  show title: "Subject" do
    attributes_table do
      row :id
      row :subject_name
      row :image do |t|
        if t.image.attached?
          link_to("View ", rails_blob_path(t.image, disposition: "attachment"))
        else
          "No image attached"
        end
      end
    end
  end

end
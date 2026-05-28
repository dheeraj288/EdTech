ActiveAdmin.register BxBlockCategories::ClassDivision, as: "ClassDivision" do
  # menu false
  
  permit_params :id, :division_name, :school_id, :school_class_id, :account_id, subject_ids: [], subject_teacher_ids: []

  filter :division_name
  # action_item :back, only: :show do
  #   link_to 'Back to Class', admin_class_path(resource.school_class_id), class: 'button'
  # end

  action_item :back, only: :show do
    if resource.school_class_id.present?
      link_to 'Back to Class', admin_class_path(resource.school_class_id), class: 'button'
    else
      "No Class Available"
    end
  end

  after_create do |class_division|
    class_division.account.update(class_division_id: class_division.id)
  end

  controller do 
    def destroy
      school_class_id = resource.school_class_id
      AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: 'Student').id,class_division_id: resource.id).delete_all
      resource.subject_teacher_ids.each do |account|
        account = AccountBlock::Account.find_by(id: account)
        account.subject_teacher_division_ids = account.subject_teacher_division_ids - [resource.id]
        account.save
      end
      AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: 'Teacher').id,class_division_id: resource.id).update(class_division_id: nil, school_class_id: nil)
      resource.destroy
      redirect_to admin_class_path(school_class_id), notice: "Class Division deleted successfully."
    end

    def update
      subject_ids = resource.subject_ids || []
      subject_ids += [params[:class_division][:subject_ids]]
      subject_teacher_ids = resource.subject_teacher_ids || []
      subject_teacher_ids += [params[:class_division][:subject_teacher_ids]]
      subject_ids = subject_ids.compact.uniq
      subject_teacher_ids = subject_teacher_ids.uniq
      resource.update(subject_ids: subject_ids, subject_teacher_ids: subject_teacher_ids)
      subject_management = resource.subject_managements.find_or_create_by!(subject_id: params[:class_division][:subject_ids], account_id: params[:class_division][:subject_teacher_ids])
      account = AccountBlock::Account.find_by(id: subject_management.account_id)
      account_subject_id = account.subject_ids || []
      account_subject_id += [params[:class_division][:subject_ids]]
      subject_management_ids = account.subject_management_ids || []
      subject_management_ids += [subject_management.id]
      subject_teacher_division_ids = account.subject_teacher_division_ids || []
      subject_teacher_division_ids += [subject_management.class_division_id]
      school_class =  subject_management.class_division.school_class_id
      subject_teacher_class_ids = account.subject_teacher_class_ids || []
      subject_teacher_class_ids += [school_class]
      account.update(subject_ids: account_subject_id.uniq, subject_management_ids: subject_management_ids.uniq, subject_teacher_division_ids: subject_teacher_division_ids.uniq, subject_teacher_class_ids: subject_teacher_class_ids.uniq)
      redirect_to admin_class_division_path(resource), notice: 'Subject and teacher updated successfully.'
    end
  end

  index do
    id_column
    column :division_name
    actions
  end

  show title: "Class Division" do |cs|
    attributes_table do
      row "Class" do
        "#{cs&.school_class&.class_number} #{cs&.division_name}"
      end

      row 'Add Subject and Teacher' do
        form_for(resource, url: admin_class_division_path(resource), method: :patch, html: { multipart: true }) do |f|
          panel 'Subject' do
            selected_subject_ids = resource.subject_ids.compact || []
            available_subjects = BxBlockCatalogue::Subject.where.not(id: selected_subject_ids)
            f.select :subject_ids, options_for_select(available_subjects.pluck(:subject_name, :id), selected: selected_subject_ids)
          end

          panel 'Subject Teacher' do
            # selected_teacher_ids = resource.subject_teacher_ids || []
            available_teachers = AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: "Teacher")).where(school_id: resource&.school_id)#.where.not(id: selected_teacher_ids)
            f.select :subject_teacher_ids, options_for_select(available_teachers.pluck(:email, :id),)
          end

          f.submit 'Update'
        end
      end
      subject_and_teacher = resource&.subject_managements
      table_for subject_and_teacher do
        column 'Subject' do |subject_management|
          subject_management.subject.subject_name
        end

        column 'Teacher' do |subject_management|
          subject_management.account.email
        end

        column 'Actions' do |subject_management|
          links = ''.html_safe
          links += link_to 'View', admin_subject_and_teacher_path(subject_management)
          links += ' '
          links += link_to 'Delete', admin_subject_and_teacher_path(subject_management), method: :delete, data: { confirm: 'Are you sure you want to delete this assignment?' }, class: 'delete_link'
          links
        end
      end

      panel "Bundle Managements" do
        if cs.bundle_managements.present?
            table_for cs.bundle_managements do
              column :title
              column :description
              column :total_pricing
              column :board
              column :number_of_ebooks
              column :ebooks do |b|
                b.ebooks.map(&:title).join(", ")
              end
              column :published
              column :actions do |bundle|
                if !bundle.published?
                  span do
                    link_to "View", edit_admin_bundle_management_path(bundle, class_division_id: bundle.class_division_id)

                  end

                  span do
                  link_to "Publish", publish_admin_bundle_management_path(bundle), method: :put, data: { confirm: "Are you sure you want to Publish this bundle?" }
                  end
                end
                span do
                  link_to "Delete", admin_bundle_management_path(bundle), method: :delete, data: { confirm: "Are you sure you want to delete this bundle?" }
                end
              end
          end
        else
          span "No bundles available."
        end

        span do
          link_to "Create New Bundle", new_admin_bundle_management_path(class_division_id: cs.id), class: "button"
        end
      end

      panel "Students in class #{class_division&.school_class&.class_number} #{class_division&.division_name}" do
        panel link_to 'Add New Student', new_admin_student_url(class_division_id: class_division.id, school_class_id: class_division.school_class_id, school_id: class_division.school_id) do 
        end
        students = AccountBlock::Account.joins(:role).where(roles: { name: "Student" }).where(class_division_id: class_division.id)
        table_for students do
          column 'Name' do |student|
            student.first_name # Assuming the Account model has a full_name method
          end

          column 'Email' do |student|
            student.guardian_email
          end

          column 'Phone number' do |student|
            student.full_phone_number
          end

          column 'Role' do |student|
            student.role
          end

          column 'School' do |student|
            student.school
          end

          column 'Student unique ID' do |student|
            student.student_unique_id
          end

          column 'Actions' do |student|
            links = ''.html_safe
            links += link_to 'View', admin_student_path(student)
            links += ' '
            links += link_to 'Edit', edit_admin_student_path(student)
            links += ' '
            links += link_to 'Delete', admin_student_path(student), method: :delete, data: { confirm: 'Are you sure you want to delete this student?' }, class: 'delete_link'
            links
          end
        end
      end
    end
  end

  form do |f|
  f.inputs do
      f.input :division_name
      class_collection = if f.object.new_record?
                            BxBlockCategories::SchoolClass.where(id: params[:school_class_id].to_i)
                          else
                            BxBlockCategories::SchoolClass.where(id: f.object.school_class_id)
                          end
      f.input :school_class_id, as: :select, collection: class_collection.pluck(:class_number, :id), include_blank: false
      account_collection = if f.object.persisted?
                              AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: "Teacher"), class_division_id: f.object.id).pluck(:email, :id)
                            else
                              AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: "Teacher"), school_id: params[:school_id], school_class_id: params[:id], class_division_id: nil).pluck(:email, :id)
                            end
      f.input :account_id, label: "Class Teacher", as: :select, collection: account_collection, include_blank: false
    end
    f.actions do
      if resource.persisted?
        f.action :submit, as: :button, label: 'Update Class Division'
        f.action :cancel#, as: :button, label: 'Cancel' ,wrapper_html: { onclick: "window.location.href = '#{admin_class_division_path(params[:id])}'" }
      else
        f.actions
      end
    end
  end
end


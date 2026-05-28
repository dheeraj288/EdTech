ActiveAdmin.register  BxBlockCategories::School, as: "Schools" do

  actions :all

  permit_params :name, :email, :board, :phone_number, :principal_name
  filter :email

  index do
    id_column
    column :name
    column :email
    column :principal_name
    column :phone_number
    column :board
    actions
  end

  show do |cs|
    attributes_table do
      row :name
      row :email
      row :principal_name
      row :phone_number
      row :board
    end

    panel "Classes" do
      panel link_to 'New School Class', new_admin_class_url(school_id: params[:id]) do 
      end
      school_classes = BxBlockCategories::SchoolClass.where(school_id: params[:id])

      table_for school_classes do
        column 'Class Number' do |school_class|
          school_class.class_number
        end

        column 'Actions' do |school_class|
          links = ''.html_safe
          links += link_to 'View', admin_class_path(school_class)
          links += ' '
          links += link_to 'Edit', edit_admin_class_path(school_class)
          links += ' '
          links += link_to 'Delete', admin_class_path(school_class), method: :delete, data: { confirm: 'Are you sure you want to delete this class?' }, class: 'delete_link'
          links
        end
      end
    end

    panel "School Admins" do
      panel link_to 'New School Admin', new_admin_school_admin_url(school_id: params[:id]) do
      end
      school_admins = AccountBlock::Account.joins(:role).where(roles: {name: "School Admin"}).where(school_id: params[:id])

      table_for school_admins do
      column :id
      column :email
      column :name do |data|
        data.first_name
      end

      column 'Actions' do |admin|
        links = ''.html_safe
        links += link_to 'View', admin_school_admin_path(admin)
        links += ' '
        links += link_to 'Edit', edit_admin_school_admin_path(admin)
        links += ' '
        links += link_to 'Delete', admin_school_admin_path(admin), method: :delete, data: { confirm: 'Are you sure you want to delete this school admin?' }, class: 'delete_link'
        links
      end
     end
    end

    panel "Teachers" do
      panel link_to 'New Teacher', new_admin_teacher_url(school_id: params[:id]) do
      end
      teachers = AccountBlock::Account.joins(:role).where(roles: {name: "Teacher"}).where(school_id: params[:id])
       table_for teachers do
      column :id
      column :email
      column :name do |data|
        data.first_name
      end
      column :school
      column :role
      column :teacher_unique_id
      column :department
      column 'Actions' do |teacher|
        links = ''.html_safe
        links += link_to 'View', admin_teacher_path(teacher)
        links += ' '
        links += link_to 'Edit', edit_admin_teacher_path(teacher)
        links += ' '
        links += link_to 'Delete', admin_teacher_path(teacher), method: :delete, data: { confirm: 'Are you sure you want to delete this teacher?' }, class: 'delete_link'
        links
      end
    end
    end
  end

  form do |f|
    f.inputs do
      f.input :name
      f.input :email
      f.input :principal_name
      f.input :phone_number
      f.input :board
    end
    f.actions
  end

  controller do
    def destroy
      resource.school_classes.flat_map(&:class_divisions).each do |div|
        AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: 'Student').id, class_division_id: div&.id).delete_all
      end
      AccountBlock::Account.where(role_id: BxBlockRolesPermissions::Role.find_by(name: 'Teacher').id, school_id: resource&.id).delete_all
      # resource.school_classes&.flat_map(&:class_divisions)&.delete_all
      class_divisions = resource.school_classes&.flat_map(&:class_divisions)
      class_divisions&.each(&:destroy) if class_divisions.present?
      resource.school_classes&.delete_all
      resource.accounts.where(role_id: BxBlockRolesPermissions::Role.find_by(name: "School Admin")).delete_all
      resource.destroy
      redirect_to admin_schools_path, notice: "School deleted successfully."
    end

  end
end

ActiveAdmin.register BxBlockCatalogue::SubjectManagement, as: "Subject And Teacher" do
  menu false
  actions :all, except: [:edit]
  permit_params :id, :subject_id, :account_id , :class_division_id, :school_class_id, :school_id
  
  filter :id

  action_item :back, only: :show do
    link_to 'Back to Class Division', admin_class_division_path(resource&.class_division_id), class: 'button'
  end


  controller do 
    def destroy
      resource.class_division&.subject_ids = resource&.class_division&.subject_ids - [resource&.subject_id]
      resource.account&.subject_teacher_division_ids = resource.account&.subject_teacher_division_ids - [resource.class_division&.school_class.id]
      resource.account&.subject_teacher_class_ids = resource.account&.subject_teacher_class_ids - [resource&.class_division_id]
      resource.account&.save
      resource&.class_division&.save
      class_division_id = resource&.class_division_id
      resource.destroy
      redirect_to admin_class_division_path(class_division_id), notice: "Subject  deleted  from class successfully."
    end
  end

  index do
    selectable_column
    id_column
    column "Subject" do |subj| 
      subj.subject.subject_name rescue nil
    end
    column "Teacher" do  |tech|
      tech.account.email rescue nil
    end
    actions
  end

  show title: "Subject" do
    attributes_table do
      row :id
      row "Subject" do
        resource.subject.subject_name rescue nil
      end
      row "Teacher" do
        resource.account.email rescue nil
      end

      panel "Video Lecture" do
        panel link_to 'Add Video Lecture',  new_admin_video_lecture_url(subject_id: resource.subject_id, subject_management_id: resource&.id, school_class_id: resource&.class_division.school_class_id, school_id: resource&.class_division.school_id, class_division_id: resource&.class_division_id, account_id: resource&.account_id) do 
        videos = BxBlockCatalogue::VideosLecture.where(subject_management_id: resource.id)
        table_for videos do
          column 'Title' do |video|
            video.title
          end

          column 'Description' do |video|
            video.description
          end

          column 'Video Link' do |video|
            if video.video.is_a?(String)
              link_to "Watch Video", video.video, target: "_blank"
            else
              "No Video attached"
            end
          end

          column 'Actions' do |video|
            links = ''.html_safe
            links += link_to 'View', admin_video_lecture_path(video)
            links += ' '
            links += link_to 'Edit', edit_admin_video_lecture_path(video)
            links += ' '
            links += link_to 'Delete', admin_video_lecture_path(video), method: :delete, data: { confirm: 'Are you sure you want to delete this video lecture?' }, class: 'delete_link'
            links
          end
         end
        end
      end

      panel "Assigment" do
        panel link_to 'Add Assigment',  new_admin_assignment_url(subject_id: resource.subject_id, subject_management_id: resource&.id, school_class_id: resource&.class_division.school_class_id, school_id: resource&.class_division.school_id, class_division_id: resource&.class_division_id, account_id: resource&.account_id) do 
        assignments = BxBlockCatalogue::Assignment.where(subject_management_id: resource.id)
      
        table_for assignments do
          column 'Title' do |assign|
            assign.title
          end

          column 'Description' do |assign|
            assign.description
          end

          column 'PDF' do |assign|
            if assign.assignment.attached?
              link_to "View PDF", rails_blob_path(assign.assignment, disposition: "attachment")
            else
              "No PDF attached"
            end
          end

          column 'Thumbnail' do |assign|
            if assign.assignment.attached?
              link_to "View PDF", rails_blob_path(assign.thumbnail, disposition: "attachment")
            else
              "No thumbnail attached"
            end
          end

          column 'Actions' do |assign|
            links = ''.html_safe
            links += link_to 'View', admin_assignment_path(assign)
            links += ' '
            links += link_to 'Edit', edit_admin_assignment_path(assign)
            links += ' '
            links += link_to 'Delete', admin_assignment_path(assign), method: :delete, data: { confirm: 'Are you sure you want to delete this assignment?' }, class: 'delete_link'
            links
          end
        end
        end
      end
    end
  end

end
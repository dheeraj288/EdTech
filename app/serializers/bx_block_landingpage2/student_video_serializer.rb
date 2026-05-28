module BxBlockLandingpage2
  class StudentVideoSerializer < BuilderBase::BaseSerializer
    include FastJsonapi::ObjectSerializer
    attributes :video_title, :subject_name, :date_assigned

    attribute :video_title do |object|
      object.title 
    end

    attribute :subject_name do |object|
      object.subject_management&.subject&.subject_name
    end

    attribute :date_assigned do |object|
      object.created_at.strftime("%-d %b %Y")
    end

    attribute :video_status do |object, params|
      account = AccountBlock::Account.find(params[:student_id])
      video = account.student_videos.find_by(videos_lecture_id: object.id)
      if video.present?
        video.status
      else
        false
      end
    end
  end
end
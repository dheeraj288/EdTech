Rails.application.routes.draw do
  get "/healthcheck", to: proc { [200, {}, ["Ok"]] }
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  namespace :admin do
    resources :bundle_managements do
      member do
        :pulish
      end
    end
  end

  namespace :account_block do
    namespace :accounts do
      resource :country_code_and_flags, only: [:show]
      resource :email_confirmations, only: [:show]
    end
  end

  namespace :bx_block_download do
    resources :downloadables, param: :reference_id, only: [] do
      collection do
        post :upload
        get :view_downloadables
        get :download
      end

      member do
        delete :delete_file
        delete :destroy
      end
    end
  end

  namespace :bx_block_forgot_password do
     resources :otps, only: :create
     resources :otp_confirmations, only: :create
     resources :passwords, only: :create
  end
 
  namespace :bx_block_navmenu do
    resources :navigation_menu
  end

  namespace :bx_block_favourites do
    resources :favourites
  end

  namespace :bx_block_comments do
     resources :comments, only: [:index, :show, :create, :update, :destroy] do
       collection do
         get :search
       end
     end
   end

    namespace :bx_block_download do
      resources :downloadables, param: :reference_id, only: [] do
        collection do
          post :upload
          get :view_downloadables
          get :download
        end

        member do
          delete :delete_file
          delete :destroy
        end
      end
    end

  namespace :bx_block_fedex_integration do
    resources :shipments, only: [:create, :show]
  end

  namespace :account_block do
    namespace :accounts do
      resources :send_otps, only: [:create]
      resources :sms_confirmations
    end
  end

  namespace :account_block do
    resources :accounts do
      collection do
        get 'users_data'
        post 'validate_unique_id'
        post 'user_data'
        patch 'deactivate'
      end
    end
  end

  namespace :bx_block_account_groups do 
    resources :groups 
  end

  namespace :bx_block_invoice do
    resources :invoice, only: [:create]
  end

  namespace :bx_block_address do 
    resources :addresses
  end 

  namespace :bx_block_annotations do 
    resources :annotations
  end  

  namespace :bx_block_profile do 
    resources :profiles do
      get 'show_about_us', on: :collection
      get 'show_faq', on: :collection
    end

    resources :passwords do
      post 'reset_password', on: :collection
    end

    put 'update', to: 'profiles#update'
    get 'show', to: 'profiles#show'

    resources :awards
    resources :courses
    resources :employment_types
    resources :hobbies
    resources :languages
    resources :validations
    resources :publication_patents
    resources :change_phone_validations
  end

  namespace :bx_block_login do
    resources :logins
  end

  namespace :bx_block_contact_us do
    resources :contacts
  end

  namespace :bx_block_coupon_cg do
    resources :coupon_code_generator
  end

  namespace :bx_block_terms_and_conditions do
    resources :terms_and_conditions do
      collection do
        get 'show'
        post 'latest_record'
        put 'accept_and_reject'
      end
    end
  end

  namespace :bx_block_categories do
    resources :sub_categories, only: [:create, :show, :index, :update, :destroy] do
      collection do
        post :update_user_sub_categories
      end
    end
  end

  namespace :bx_block_push_notifications do
    resources :push_notifications, only: [:index, :create, :update, :show]
  end

  namespace :bx_block_categories do
    resources :schools do
      collection do
      end
    end
  end

  namespace :bx_block_analytics7 do
    resources :school_admin_analytics do
      collection do
        get 'get_all_data'
      end
    end
    resources :publisher_analytics do
      get 'publisher_analytics', on: :collection
    end
  end
  namespace :bx_block_payments do
    resources :payu do
      collection do
        post :success
        post :failure
      end
    end
  end
  namespace :bx_block_landingpage2 do
    get 'landingpages/students_and_downloads_search_for_teacher', to: 'landingpages#students_and_downloads_search_for_teacher'
  end
  namespace :bx_block_landingpage2 do
    resources :landingpages, only: [:index] do
      collection do
        get :show_bundle
        get :show_ebooks
        get :list_subject
        get :class_listing
        get :division_listing
      end
      member do
        get :student_find
        get :show_one_book_details
        get :student_assigned_ebook_index
        get :student_assigned_assignment_index
        get :student_assigned_video_index
      end
    end
    resources :school_admin_landingpages do
      post 'get_users', on: :collection
      post 'show_student_detail', on: :collection
      post 'show_teacher_detail', on: :collection
      get 'students_teachers_publishers_for_school_admin', on: :collection
    end
  end

  namespace :bx_block_landingpage2 do
    resources :student_landingpages do
      collection do
        get :assigned_assignment_index
        get :ebook_show_all
        post :hide_ebook
        post :mark_as_complete_assignment
        post :mark_ebook_completed
        post :assignment_ebook_download
      end
    end
  end

  namespace :bx_block_knowyourcustomerkycverification2 do
   resources :payu_merchants
  end


  namespace :bx_block_bulk_uploading do
    post 'ebook_assigns/purchased_ebooks', to: 'ebook_assigns#purchased_ebooks'
    post 'ebook_assigns/purchased_assigned_ebooks', to: 'ebook_assigns#purchased_assigned_ebooks'
    post 'ebook_assigns/mark_ebook_completion', to: 'ebook_assigns#mark_ebook_completion'
    resources :bundles, only: [:show]
    resources :ebooks do
      post 'get_ebooks', on: :collection
    end
    resources :ebook_assigns do
      post :ebook_assign, on: :collection
    end
  end

  namespace :bx_block_categories do
    resources :categories do
      collection do
          post :update_user_categories
      end
    end
  end

  namespace :bx_block_catalogue do
    get 'study_materials/fetch_definition', to: 'study_materials#fetch_definition'
    resources :study_materials do
      collection do
        get :video_lecture
        get :video_and_assignment_for_student
        get :video_and_assignment_for_teacher 
        get :video_and_assignment_for_school_admin
        get :student_details_video
        get :student_details_assignment
        get :student_details_ebook
        post :update_video_status
        get :video_and_assignment_search_for_student
        get :ebooks_assignments_search_for_student
        get :study_materials_search_for_teacher
      end
    end
    resources :brands
    resources :tags
    resources :catalogues
    resources :reviews
    resources :catalogues_variants_colors
    resources :catalogues_variants_sizes
    resources :catalogues_variants
  end
  namespace :bx_block_elasticsearch do
    resources :search do
      collection do
        get :search_content
      end
    end
  end

  namespace :bx_block_elasticsearch do
    resources :articles
  end

  namespace :bx_block_plan do
    resources :plans
  end

  namespace :bx_block_stripe_integration do
    resources :payment_methods, only: [:index]
  end
  namespace :bx_block_splitpayments do
    post :split_payment, to: 'splitpayments#split_payment'
  end

  namespace :bx_block_posts do
    resources :posts
    get :search, to: 'posts#search'
  end

  namespace :bx_block_content_management do
    resources :authors
    resources :content_types, only: [:index]
    resources :exams, only: [:index, :show]
    resources :tags, only: [:index]
  end

  namespace :bx_block_order_management do
    resources :orders do
    end
    post :add_order_items, to: 'orders#add_order_items'
    delete :remove_order_items, to: 'orders#remove_order_items'
  end

  namespace :bx_block_documentstorage2 do
    resources :my_book_stores, only: [:index] do
      collection do
        get :show_bundle
        get :show_ebooks
        get :show_subject_folders
        get :show_folder_ebooks
        get :show_all_ebooks_for_teacher
      end
      member do
        get :show_one_book_details
        get :show_one_bundle_details
      end
    end
    resources :publisher_my_book_stores do
      collection do
        get :published_book_list
      end
    end
    resources :school_admin_book_stores do
      collection do
        post :student_details_ebooks
      end
    end
  end

  namespace :bx_block_shopping_cart do
    resources :order_items do
      collection do
        get :cart_count
      end
    end
  end

  namespace :bx_block_payments do
    resources :razorpays do
    end
  end

  namespace :bx_block_datastorage do
    resources :file_documents
    resources :teacher_documents do
      collection do
        post :downloaded_ebooks
      end
    end
  end

  namespace :bx_block_settings do
      resources :settings
  end

  namespace :bx_block_roles_permissions do
    get :list_users, to: 'account_details#list_users'
  end

  namespace :bx_block_profile_bio do
      resources :view_profiles
      resources :profile_bios
      resources :preferences
      get :reset_preference, to: 'preferences#reset_preference'
  end

  namespace :bx_block_comments do
    resources :comments
  end

  namespace :bx_block_dashboard do
    resources :candidates, only: [:index, :create]
    resources :publisher_dashboard do
      collection do
        get :overview
        post :school_details
      end
    end
  end

  namespace :bx_block_location do
    resources :vans do
      collection do
        get :near_vans
        get :estimated_arrival_time
      end
    end
  end

  namespace :bx_block_like do
    resources :likes do
    end
  end

  namespace :bx_block_language_options do
    resources :languages do
      collection do
        patch :set_app_language
        put :update
        get :get_all_translations
        get :last_translation_time
      end
    end
  end

  namespace :bx_block_favourites do 
    resources :favourites   
  end

  namespace :bx_block_dashboardguests do
    resources :companies
    resources :dashboard_guests do
      # collection do
      #   get :portfolio
      # end
    end

  end
end

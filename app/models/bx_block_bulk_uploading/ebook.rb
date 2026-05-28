# frozen_string_literal: true
require 'pdf/reader'
require 'searchkick'
module BxBlockBulkUploading
  class Ebook < BxBlockBulkUploading::ApplicationRecord
    self.table_name = :bx_block_bulk_uploading_ebooks
    include Searchkick
    
    has_and_belongs_to_many :bundle_managements,
                            join_table: 'bundles_ebooks',
                            class_name: 'BxBlockBulkUploading::BundleManagement',
                            foreign_key: 'bx_block_bulk_uploading_ebook_id',
                            association_foreign_key: 'bx_block_bulk_uploading_bundle_id'
    has_one_attached :excel_file
    has_one_attached :pdf
    has_many_attached :images
    has_many :ebook_allotments, class_name: "BxBlockBulkUploading::EbookAllotment", dependent: :destroy
    has_many :accounts,  class_name: "AccountBlock::Account", through: :ebook_allotments
    has_many :remove_books, class_name: 'RemoveBook', foreign_key: 'ebook_id', dependent: :destroy
    has_many :remove_students, through: :remove_books, source: :account
    has_many :order_items, class_name: 'BxBlockShoppingCart::OrderItem', dependent: :destroy
    # belongs_to :class_division, class_name: "BxBlockCategories::ClassDivision", optional: true
    has_many :bulk_order_items, class_name: 'BxBlockOrderManagement::OrderItem', foreign_key: 'ebook_id', dependent: :destroy
    has_many :student_assignments, class_name: 'BxBlockCatalogue::StudentAssignment', dependent: :destroy
    has_many :mark_ebook_completions, class_name: "BxBlockBulkUploading::MarkEbookCompletion", dependent: :destroy

    before_save :publication_date_cannot_be_in_the_future
    validates :pdf, content_type: ['application/pdf']#, attached: true
    validates :images, content_type: ['image/png', 'image/jpg', 'image/jpeg']
    validates :title, presence: true, uniqueness: true, length: { maximum: 100 }
    validates :author, presence: true, length: { maximum: 100 }
    validates :edition, presence: true, length: { maximum: 100 }
    validates :description, presence: true, length: { maximum: 300 }
    validates :publisher, presence: true
    validates :board, presence: true
    validates :subject, presence: true
    validates :school_class_id, presence: true
    validates :language, length: { maximum: 70 }
    validates :price, presence: true #, numericality: { greater_than: 0 }
    validate :valid_date_format
    validates_format_of :commission_percentage, with: /\A\d+(\.\d+)?%?\z/, message: 'should be a valid percentage'
    validate :validate_max_images
    validate :valid_board
    validate :valid_school_class_id
    validate :valid_subject
    validate :valid_publisher

    def pdf_url
      pdf.attached? ? Rails.application.routes.url_helpers.rails_blob_path(pdf, only_path: true) : nil
    end

    def publisher_amount
      ebook_price = self.price
      commission_percentage = self.commission_percentage.to_i
      ebook_price*(1 - commission_percentage/100.0)
    end

    def admin_amount
      self.price * (self.commission_percentage.to_i/100.0)
    end

    private

    def valid_date_format
	    if publication_date.present? && !publication_date.to_s.match(/\A\d{4}-\d{2}-\d{2}\z/)
	      errors.add(:publication_date, "has an invalid date format. Please use YYYY-MM-DD format.")
	    end
	  end

    def validate_max_images
      return unless images.attached? && images.length > 3

      errors.add(:images, 'cannot have more than 3 attached images')
    end

    def publication_date_cannot_be_in_the_future
      errors.add(:publication_date, "Future date is not allow to select.") if publication_date.present? && publication_date > Date.today
    end

    def valid_board
      errors.add(:board, "is not valid!") unless BxBlockCategories::School.distinct.pluck(:board).include?(board)
    end

    def valid_school_class_id
      errors.add(:school_class_id, "is not valid") unless (1..12).include?(school_class_id.to_i)
    end

    def valid_subject
      errors.add(:subject, "is not valid!") unless BxBlockCatalogue::Subject.distinct.pluck(:subject_name).include?(subject)
    end

    def valid_publisher
      unless AccountBlock::Account.joins(:role).where(roles: { name: "Publisher" }).distinct.pluck(:publication_house_name).include?(publisher)
        errors.add(:publisher, "is not valid")
      end
    end
  end
end
 
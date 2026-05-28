# frozen_string_literal: true
# require 'pdf/reader'

module BxBlockBulkUploading
  class BundleManagement < BxBlockBulkUploading::ApplicationRecord
    self.table_name = :bx_block_bulk_uploading_bundles
    before_save :calculate_revised_price
    before_save :calculate_number_of_ebooks
    
    belongs_to :class_division, class_name: "BxBlockCategories::ClassDivision", optional: true
    has_many_attached :cover_images
    has_and_belongs_to_many :ebooks,
                          join_table: 'bundles_ebooks',
                          class_name: 'BxBlockBulkUploading::Ebook',
                          foreign_key: 'bx_block_bulk_uploading_bundle_id',
                          association_foreign_key: 'bx_block_bulk_uploading_ebook_id'
    
    accepts_nested_attributes_for :ebooks
    has_many :order_items, class_name: 'BxBlockShoppingCart::OrderItem', dependent: :destroy                
    validates :title, presence: true, length: { in: 1..100 }
    validates :description, presence: true, length: { in: 1..300 }
    validates :total_pricing, presence: true
    validates :board, presence: true
    validates :cover_images, attached: true, content_type: ['image/png', 'image/jpg', 'image/jpeg']
    # validate :validate_max_images
    validate :validate_max_images
    validate :tag_word_count

    def calculate_revised_price
      selected_ebook_prices = self.ebooks.map(&:price)
      self.total_pricing = selected_ebook_prices.sum
    end

    def calculate_number_of_ebooks
      self.number_of_ebooks = self.ebooks.size 
    end
    private
    def validate_max_images
      return unless cover_images.attached? && cover_images.length > 3

      errors.add(:cover_images, 'cannot have more than 3 attached cover_images')
    end

    def tag_word_count
      if self.tag.present? && self.tag.size > 20
        errors.add(:tag, "Cannot have more than 20 characters")
      end
    end
  end
end

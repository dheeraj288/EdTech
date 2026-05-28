module BxBlockBulkUploading
  class BundlesController < ApplicationController
    before_action :validate_json_web_token, :current_user

    def show
      #api to check ebooks if they are already purchased or not, so that others can be purchsed without duplication
      bundle = BxBlockBulkUploading::BundleManagement.find(params[:id])
      ebooks_with_flag = []
      if bundle && !bundle.ebooks.empty?
         ebooks_with_flag = show_bundle_with_purchased_status(bundle, current_user)
      end

      value = calculate_total_price(ebooks_with_flag) if ebooks_with_flag.present?
      price = value[:total] if value.present?
      count = value[:item_count] if value.present?
      tax = BxBlockPayments::Tax.first
      tax_percentage = tax&.tax.to_i
      tax_amount = (price*tax_percentage)/100 if tax_percentage && price.present?
      total = price + tax_amount if price && tax_amount
      
      render json: {
                data: {
                   ebooks: ebooks_with_flag,
                   price: price,
                   total: total,
                   tax_value: tax_percentage,
                   item_count: count,
                   total_item: ebooks_with_flag.count,
                   tax_amount: tax_amount,
                   class: bundle&.class_division&.school_class&.class_number,
                   cart_id: bundle.id
                        } 
                   }, 
              status: :ok

    end

    private

    def show_bundle_with_purchased_status(bundle, current_user)
      #list of books with a flag weather to let them buy it or not
      purchased_ebook_ids = purchased_book_ids(current_user)
      deleted_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: current_user.id, previously_downloaded_status: true).pluck(:ebook_id)
      books = bundle.ebooks.map do |book|
        assigned_book = BxBlockBulkUploading::EbookAllotment.where(student_id: current_user.id, ebook_id: book.id).first
        
        if book.present?
        { 
          id: book.id,  
          title: book.title,
          author: book.author,
          price: book.price,
          assigned: assigned_book.present?,
          image_url: if book.images.attached?
                        host = request.protocol + request.host_with_port
                        image = book.images.first
                        host + Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true)
                      else
                        nil
                      end,
          class: book.school_class_id,
          ebook_purchased_status: if purchased_ebook_ids.include?(book.id)
                                     deleted_ebook_ids.include?(book.id)
                                 else
                                    true
                                 end
                    
        }
        end
      end

      books
    end

    def purchased_book_ids(current_user)
      BxBlockOrderManagement::OrderItem.joins('INNER JOIN order_management_orders ON order_management_orders.id =order_items.order_management_order_id')
                          .where(order_management_orders: { account_id: current_user.id, status: "placed" })
                          .pluck(:ebook_id)
    end

    def calculate_total_price(ebooks)
      return nil unless ebooks.present?

      total = ebooks.sum {|book| book[:ebook_purchased_status
      ]? book[:price].to_i : 0}

      count = ebooks.count {|book| book[:ebook_purchased_status]}

      {
        total: total,
        item_count: count
      }
    end

  end
end

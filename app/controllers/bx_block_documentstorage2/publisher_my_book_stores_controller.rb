
module BxBlockDocumentstorage2
	class PublisherMyBookStoresController < ApplicationController

    def published_book_list
      account = AccountBlock::Account.find_by(id: @token.id)
      publication_house_name = account.publication_house_name
      ebooks_query = BxBlockBulkUploading::Ebook.where(publisher: publication_house_name)
      
      if params[:search_term].present?
        search_term = params[:search_term].downcase
        ebooks_query = ebooks_query.where("lower(title) LIKE ? OR lower(board) = ? OR lower(subject) LIKE ?", "%#{search_term}%", search_term, "%#{search_term}%")
      end
      
      ebooks = ebooks_query.page(params[:page]).per(params[:per_page])
      
      render json: { ebook:BxBlockDocumentstorage2::PublishedbookSerializer.new(ebooks).serializable_hash, ebook_count: ebooks.count}, status: :ok
    end

  end 
end


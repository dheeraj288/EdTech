 module BxBlockDashboard
  class PublisherDashboardController <  BxBlockDashboard::ApplicationController
  PUBLISHER_CONDITION = ->(publication_house_name) { ['bx_block_bulk_uploading_ebooks.publisher = ?', publication_house_name] }

  def index
     if valid_user?
       @publisher = current_user.publication_house_name
       @top_buyers = schools(@publisher)
       @top_selling_books= top_selling_books(@publisher)
      
       render json: {data: {
          top_buyers: @top_buyers,
          top_selling_books: @top_selling_books,
         }
      }, status: :ok
    else
      render json: {
        message: "User not authorised"
      }, status: 400
    end
  end

  def school_details
    if valid_user?
      @filter_type = params[:filter_type] 
      filters = @filter_type ? build_filters(@filter_type) : nil
      @publisher = current_user.publication_house_name
      search_term = params[:search]
      page = params[:page] || 1
      per_page = params[:per_page] || 5

      school_details = schools(@publisher,filters, search_term, page, per_page)
      render json: {school_details: school_details}, status: :ok
    else
      render json: {
        message: "User is not authorised"
      }, status: 400
    end

  end

  def overview
     if valid_user?
       @filter_type = params[:filter_type]
       filters = @filter_type ? build_filters(@filter_type) : nil
       @publisher = current_user.publication_house_name
       @total_ebooks_sold = total_ebooks_sold_for_publisher(@publisher)
       @total_revenue = total_revenue_for_publisher(@publisher)
       @total_users = total_users_for_publisher(@publisher)

       @total_ebooks_sold_change = total_ebooks_sold_for_publisher(@publisher, filters)
       @total_revenue_change = total_revenue_for_publisher(@publisher, filters)
       @total_users_change = total_users_for_publisher(@publisher, filters)

      @changes = {
      total_ebooks_sold_change: @total_ebooks_sold_change,
      total_revenue_change: @total_revenue_change,
      total_users_change: @total_users_change
        }

       render json: {data: {
          total_ebooks_sold: @total_ebooks_sold,
          total_revenue: @total_revenue ,
          total_users: @total_users,
          changes: @changes
         }
      }, status: :ok
    else
      render json: {
        message: "User unauthorised"
      }, status: 400
    end
  end

  private

    def schools(publication_house_name, filters={}, search_term=nil, page=1, per_page=3)
      data = BxBlockCategories::School.joins("INNER JOIN accounts ON accounts.school_id = schools.id").joins("INNER JOIN order_management_orders ON order_management_orders.account_id = accounts.id").joins("INNER JOIN order_items ON order_items.order_management_order_id = order_management_orders.id").joins('INNER JOIN bx_block_bulk_uploading_ebooks ON bx_block_bulk_uploading_ebooks.id = order_items.ebook_id')
        .where(PUBLISHER_CONDITION.call(publication_house_name))
        .select('schools.*, COUNT(order_items.id) AS total_orders, SUM(bx_block_bulk_uploading_ebooks.price * (1 - CAST(bx_block_bulk_uploading_ebooks.commission_percentage AS NUMERIC) / 100.0)) AS revenue').group('schools.id').order('revenue DESC').page(page).per(per_page)
        data = data.where("schools.name ILIKE ?", "%#{search_term}%") if search_term.present?

        data = apply_date_filters(data, filters, BxBlockOrderManagement::OrderItem.arel_table[:created_at]) if filters.present?

        data
    end 

    def top_selling_books(publication_house_name)
      data = BxBlockBulkUploading::Ebook.joins(:bulk_order_items)
                    .where(PUBLISHER_CONDITION.call(publication_house_name))
                    .select('bx_block_bulk_uploading_ebooks.id,bx_block_bulk_uploading_ebooks.title, bx_block_bulk_uploading_ebooks.price, COUNT(order_items.id) AS total_sold, SUM(bx_block_bulk_uploading_ebooks.price * (1 - CAST(bx_block_bulk_uploading_ebooks.commission_percentage AS NUMERIC) / 100.0)) AS revenue')
                    .group('bx_block_bulk_uploading_ebooks.id')
                    .order('revenue DESC')
                    .limit(3)
    end

    def total_ebooks_sold_for_publisher(publication_house_name, filters={})
      data = BxBlockBulkUploading::Ebook.joins(:bulk_order_items)
                                 .where(PUBLISHER_CONDITION.call(publication_house_name))

      if filters.present?
        data = apply_date_filters(data, filters, BxBlockOrderManagement::OrderItem.arel_table[:created_at])
      end
      data.count
    end

    def total_revenue_for_publisher(publication_house_name, filters={})
      data = BxBlockOrderManagement::OrderItem.joins(:ebook)
                     .where(PUBLISHER_CONDITION.call(publication_house_name))

      if filters.present?               
        data = apply_date_filters(data, filters, BxBlockOrderManagement::OrderItem.arel_table[:created_at])
      end
      data.sum('bx_block_bulk_uploading_ebooks.price * (1 - CAST(bx_block_bulk_uploading_ebooks.commission_percentage AS NUMERIC )/ 100.0)')
    end

    def total_users_for_publisher(publication_house_name, filters={}) 
      query = BxBlockOrderManagement::OrderItem.joins(order: :account)
      .joins(:ebook) 
      .where('bx_block_bulk_uploading_ebooks.publisher = ?', publication_house_name) 


        if filters.present?
          # end_date = filters[:end_date] + 2
          # query = query.where('order_management_orders.created_at BETWEEN ? AND ?', filters[:start_date], end_date)
         
          start_date = filters[:start_date]
          end_date = filters[:end_date]+1

          orders_table = BxBlockOrderManagement::Order.arel_table
          query = query.where(orders_table[:created_at].between(start_date..end_date))
        end
      
      query.distinct.count('accounts.id') 
    end

    def valid_user?
      (current_user.role.name == 'Publisher' && current_user.publication_house_name.present?) ? true : false
    end

    def build_filters(filters)
      if filters
        end_date = Date.today + 2
      start_date = case filters
             when 'weekly' 
              1.week.ago.to_date
             when 'monthly' 
              1.month.ago.to_date
             when 'yearly' 
              1.year.ago.to_date
             else 'weekly' 
              nil
             end

        {
          start_date: start_date, 
          end_date: end_date
        }
      end
    end

    # def previous_period_dates(period)
    #   case period
    #   when 'weekly'
    #     {start_date: Time.current.beginning_of_week - 1.week, end_date: Time.current.end_of_week - 1.week}
    #   when 'monthly'
    #     {start_date: Time.current.beginning_of_month - 1.month, end_date:Time.current.end_of_month - 1.month}
    #   when 'yearly'
    #     {start_date: Time.current.beginning_of_year - 1.year, end_date: Time.current.end_of_year - 1.year}
    #   else
    #     {start_date: Time.current.beginning_of_day - 1.week, end_date: Time.current.end_of_day - 1.day}
    #   end
    # end

    def apply_date_filters(data, filters, column)

      if filters[:start_date].present? && filters[:end_date].present? && data.present?
        data = data.where(column.gteq(filters[:start_date]).and(column.lteq(filters[:end_date])))
      end 
      data
    end

  end
end
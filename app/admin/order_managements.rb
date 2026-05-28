ActiveAdmin.register BxBlockOrderManagement::Order, as: "All Orders" do
  menu parent: ["Order Management"]
  actions :all, except: [:new, :edit, :destroy]

  permit_params :order_number, :amount, :status, :account_id, :total_tax, :order_status_id, :tax_charges, :confirmed_at, :cancelled_at, :placed_at, :order_date, :total
  filter :order_number
  
  index do
    selectable_column
    id_column
    column :order_number
    column :amount
    column :status 
    column :account_id do |order|
      order.account.first_name
    end
    column :order_date do |order|
      if order.order_date.present?
        order.order_date.strftime("%Y-%m-%d %H:%M:%S")
      end
    end
    actions
  end

  show do
    attributes_table do
      row :order_number
      row :amount
      row :status
      row :account_id do |o|
        o.account.first_name
      end
      row :order_date do |order|
      if order.order_date.present?
        order.order_date.strftime("%Y-%m-%d %H:%M:%S")
      end
    end
      row :tax_charges
      row :total_tax
      row :total
    end

    panel "Order Items" do
      table_for resource.order_items do
        column :id
        column :ebook do |item|
          item.ebook_name
        end
        column :total_price
        column :publisher_amount do |item|
          '%.2f' % item.ebook.publisher_amount
        end
        column :admin_amount do |item|
          '%.2f' % item.ebook.admin_amount
        end
        column :status
      end
    end
    active_admin_comments
  end


  # def publisher_amount

end

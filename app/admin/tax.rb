ActiveAdmin.register BxBlockPayments::Tax, as: "Tax Percentage" do
  menu parent: ["Books Library"]

  actions :all

  permit_params :tax
  filter :id

  index do
    selectable_column
    id_column
    column :tax_percentage do |tax|
      tax.tax
    end
    actions
  end

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :tax, label: "Tax Percentage", required: true
    end
    f.actions
  end
end
FactoryBot.define do
  factory :post, class: 'BxBlockPosts::Post' do
    name { 'Sample Post' }
    description { 'Sample description' }
    body { 'Post body' }
    category_id { 1 }
    sub_category_id { 1 }
    account_id { 1 }
  end
end
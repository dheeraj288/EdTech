FactoryBot.define do
  factory :sub_category, class: 'BxBlockCategories::SubCategory' do
    name { "Sample SubCategory #{rand(1000)}" }
    rank { rand(1..10) }
    parent_id { nil }
trait :with_categories do
  after(:build) do |sub_category|
    sub_category.categories << create_list(:category, 2)
  end
end

trait :with_parent do
  transient do
    parent_sub_category { create(:sub_category) }
  end

  after(:build) do |sub_category, evaluator|
    sub_category.parent_id = evaluator.parent_sub_category.id
  end
end

trait :with_categories_and_parent do
  with_categories
  with_parent
end

  end
end
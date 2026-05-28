module BxBlockPosts
  class PostSerializer < BuilderBase::BaseSerializer

    attributes *[
        :id,
        :name,
        :description,
        :body,
        :location,
        :account_id,
        :category_id,
        :sub_category_id,
        :created_at,
        :updated_at
    ]

  end
end

module BxBlockContactUs
  class ContactSerializer < BuilderBase::BaseSerializer
    attributes *[
        :name,
        :email,
        :phone_number,
        :description,
        :created_at,
    ]

    attribute :account do |object|
      AccountBlock::AccountSerializer.new(object.account)
    end

  end
end

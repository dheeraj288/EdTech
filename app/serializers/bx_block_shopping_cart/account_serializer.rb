module BxBlockShoppingCart
  class AccountSerializer < BuilderBase::BaseSerializer
    attribute :user_type do |acc|
      acc&.role.name
    end

    attribute :name do |acc|
      acc&.first_name
    end

    attribute :student_id do |acc|
      acc&.student_unique_id
    end

    attribute :phone_number do |acc|
      acc&.full_phone_number
    end

    attribute :class do |acc|
      acc&.class_division&.school_class&.class_number
    end

    attribute :division do |acc|
      acc&.class_division&.division_name
    end

    attribute :guardian_name do |acc|
      acc&.guardian_name
    end
  end
end

module BxBlockPayments
  class Tax < BxBlockPayments::ApplicationRecord
    self.table_name = :taxes

    validate :only_one_entry_allowed
    validates :tax, presence: true
    validates_format_of :tax, with: /\A\d{1,2}(\.\d{1,2})?%?\z/, message: 'should be a valid percentage'

    def self.ransackable_attributes(auth_object = nil)
      ["id", "tax"]
    end

    def only_one_entry_allowed
      if Tax.exists? && !self.persisted?
        errors.add(:base, 'Only one entry is allowed, please delete the existing one to create a new entry.')
      end
    end
  end
end
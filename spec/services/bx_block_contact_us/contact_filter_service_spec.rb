require 'rails_helper'

RSpec.describe BxBlockContactUs::ContactFilter, type: :service do
  before(:each) do
    BxBlockContactUs::Contact.delete_all

    @contact1 = BxBlockContactUs::Contact.create!(name: 'John Doe', email: 'john@example.com', created_at: Date.new(2023, 9, 15))
    @contact2 = BxBlockContactUs::Contact.create!(name: 'Jane Doe', email: 'jane@example.com', created_at: Date.new(2023, 10, 10))
    @contact3 = BxBlockContactUs::Contact.create!(name: 'Doe John', email: 'doe.john@example.com', created_at: Date.new(2023, 8, 5))
  end

  describe '#call' do
    context 'when no query_params are provided' do
      it 'returns all records' do
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, nil)
        result = filter.call
        expect(result).to contain_exactly(@contact1, @contact2, @contact3)
      end
    end
    context 'when filtering by "equals" comparator' do
      it 'returns the record with the exact match' do
        query_params = ActionController::Parameters.new({ name: { value: 'John Doe', comparator: 'equals' } })
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact1)
      end
    end

    context 'when filtering by "contains" comparator' do
      it 'returns the records containing the string in the name' do
        query_params = ActionController::Parameters.new({ name: { value: 'Doe', comparator: 'contains' } })
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact1, @contact2, @contact3)
      end
    end

    context 'when filtering by "starts_with" comparator' do
      it 'returns the records where the name starts with the string' do
        query_params = ActionController::Parameters.new({ name: { value: 'Doe', comparator: 'starts_with' } })
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact3)
      end
    end

    context 'when filtering by "ends_with" comparator' do
      it 'returns the records where the name ends with the string' do
        query_params = ActionController::Parameters.new({ name: { value: 'Doe', comparator: 'ends_with' } })
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact1, @contact2)
      end
    end

    context 'when filtering by date range with "between" comparator' do
      it 'returns the records between the given dates' do
        query_params = ActionController::Parameters.new({ created_at: { from: '2023-09-01', to: '2023-10-01', comparator: 'between' } })
        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact1)
      end
    end

    context 'when using an unsupported comparator' do
      it 'returns an empty string' do
        query_params = ActionController::Parameters.new({
          name: { value: 'Doe', comparator: 'unsupported_comparator' }
        })

        filter = BxBlockContactUs::ContactFilter.new(BxBlockContactUs::Contact, query_params)
        result = filter.call

        expect(result).to contain_exactly(@contact1, @contact2, @contact3)
      end
    end
  end
end
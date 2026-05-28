require 'rails_helper'

module BxBlockContentManagement
  class DummyClass
    extend Interface
    need_to_implement :foo, :bar
  end
end

RSpec.describe BxBlockContentManagement::Interface do
  let(:dummy_instance) { BxBlockContentManagement::DummyClass.new }

  it 'raises error when unimplemented method is called' do
    expect { dummy_instance.foo }.to raise_error(RuntimeError, 'Not implemented foo, please add method to your module.')
    expect { dummy_instance.bar }.to raise_error(RuntimeError, 'Not implemented bar, please add method to your module.')
  end
end
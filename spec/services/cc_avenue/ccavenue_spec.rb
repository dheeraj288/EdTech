require 'rails_helper'
require 'openssl'
require 'digest'

RSpec.describe CcAvenue::Ccavenue, type: :model do
  let(:key) { 'my_secret_key' }
  let(:plain_text) { 'Hello, World!' }
  let(:ccavenue) { CcAvenue::Ccavenue.new }

  describe '#encrypt' do
    it 'encrypts the plain text correctly' do
      encrypted_text = ccavenue.encrypt(plain_text, key)

      expect(encrypted_text).not_to eq(plain_text)
      expect(encrypted_text).to match(/[0-9a-f]+/) 
    end
  end

  describe '#decrypt' do
    it 'decrypts the encrypted text correctly' do
      encrypted_text = ccavenue.encrypt(plain_text, key)
      decrypted_text = ccavenue.decrypt(encrypted_text, key)

      expect(decrypted_text).to eq(plain_text)
    end

    it 'returns nil for invalid cipher text' do
      invalid_cipher_text = 'invalid_cipher_text'
      decrypted_text = ccavenue.decrypt(invalid_cipher_text, key)
      expect(decrypted_text).to be_nil
    end
  end
end

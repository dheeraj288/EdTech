# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BxBlockComments::Comment, type: :model do
  describe 'validations' do
    it 'is invalid without a comment' do
      comment = BxBlockComments::Comment.new(comment: nil)
      expect(comment).not_to be_valid
      expect(comment.errors[:comment]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      association = described_class.reflect_on_association(:account)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('AccountBlock::Account')
    end

    it 'belongs to a commentable entity' do
      association = described_class.reflect_on_association(:commentable)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:polymorphic]).to be true
    end
  end

  describe '.policy_class' do
    it 'returns the correct policy class' do
      expect(BxBlockComments::Comment.policy_class).to eq(::BxBlockComments::CommentPolicy)
    end
  end
end

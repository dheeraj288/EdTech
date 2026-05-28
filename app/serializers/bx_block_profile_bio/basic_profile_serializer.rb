# frozen_string_literal: true

# profile serializer
module BxBlockProfileBio
  # BxBlockProfileBio module
  # rubocop:disable Metrics/BlockLength, Metrics/ClassLength
  class BasicProfileSerializer < BuilderBase::BaseSerializer
    attributes(:age, :gender, :created_at, :updated_at)
  end
  # rubocop:enable Metrics/BlockLength,Metrics/ClassLength
end

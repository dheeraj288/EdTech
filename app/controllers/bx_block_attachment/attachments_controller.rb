module BxBlockAttachment
  class AttachmentsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
  end
end

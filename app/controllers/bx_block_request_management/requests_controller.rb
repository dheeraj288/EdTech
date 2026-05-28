module BxBlockRequestManagement
  class RequestsController < ApplicationController
    include BuilderJsonWebToken::JsonWebTokenValidation
   
  end
end

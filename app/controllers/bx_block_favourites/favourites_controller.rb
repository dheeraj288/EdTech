module BxBlockFavourites
  class FavouritesController < ApplicationController
    def index

      favourites = BxBlockFavourites::Favourite.where(user_id: current_user.id)
      if params[:favouriteable_type]
        favourites = favourites.where(favouriteable_type: params[:favouriteable_type])
      end

      favourites.present?
        serializer = BxBlockFavourites::FavouriteSerializer.new(favourites)
        render json: serializer.serializable_hash,
          status: :ok
    end

    def create
      favourite = BxBlockFavourites::Favourite.new(
        favourites_params.merge({user_id: current_user.id})
      )
    favourite.save
        serializer = BxBlockFavourites::FavouriteSerializer.new(favourite)
        render json: {
          message: "Favourite successfully created",
          favourite: serializer.serializable_hash
        }, status: :ok
    rescue => e
      render json: {errors: e.message}, status: :unprocessable_entity
    end


    def destroy
      favourite =
        BxBlockFavourites::Favourite.find(params[:id])
      if favourite.destroy
        render json: {message: "Destroy successfully"},
          status: :ok
      end
    end

    private

    def favourites_params
      params.require(:data).permit(
        :favouriteable_id, :favouriteable_type)
    end
  end
end

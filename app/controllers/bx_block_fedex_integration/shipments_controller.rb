module BxBlockFedexIntegration
  class ShipmentsController < ApplicationController
    def create
      create_shipment = CreateShipment.new(shipment_params)

      if create_shipment.save
        render json: { shipment: CreateShipmentSerializer.new(create_shipment).serializable_hash }, status: :created
      else
        render json: response, status: :unprocessable_entity
      end
    end

    def show
      shipment = CreateShipment.find(params[:id])

      if shipment.present?
        render json: { shipment: CreateShipmentSerializer.new(shipment).serializable_hash }, status: :ok
      else
        render json: shipment, status: :not_found
      end
    end

    private

    def shipment_params
      params.permit( :shipper_id, :waybill,
      )
    end
  end
end

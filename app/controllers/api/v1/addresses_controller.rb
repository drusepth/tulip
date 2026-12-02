module Api
  module V1
    class AddressesController < BaseController
      def parse
        query = params[:query].to_s.strip
        if query.blank?
          return render json: { error: "Query is required" }, status: :unprocessable_entity
        end

        results = Geocoder.search(query)
        result = results.first

        if result.nil?
          return render json: { error: "Could not parse address" }, status: :not_found
        end

        address_data = result.data["address"] || {}

        street_parts = [
          address_data["house_number"],
          address_data["road"]
        ].compact
        street = street_parts.any? ? street_parts.join(" ") : nil

        city = address_data["city"] ||
               address_data["town"] ||
               address_data["village"] ||
               address_data["municipality"] ||
               address_data["hamlet"]

        render json: {
          address: street,
          city: city,
          state: address_data["state"],
          country: address_data["country"],
          postcode: address_data["postcode"],
          latitude: result.latitude,
          longitude: result.longitude,
          display_name: result.data["display_name"]
        }
      end
    end
  end
end

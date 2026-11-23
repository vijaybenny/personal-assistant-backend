
require "rails_helper"

RSpec.describe "API V1 Outfit Recommendations", type: :request do
  let(:user) { create(:user) }

  let(:endpoint) do
    "/api/v1/outfit_recommendations"
  end

  let(:payload) do
    {
      outfit_recommendation: {
        occasion: "office",
        style: "smart casual",
        preferences: "Comfortable outfits with subtle colours",
        excluded_item_ids: []
      }
    }
  end

  describe "POST /api/v1/outfit_recommendations" do
    context "when unauthenticated" do
      it "rejects the request" do
        post endpoint, params: payload, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated" do
      before do
        sign_in user
      end

      it "accepts the recommendation request" do
        # We'll add the service expectation once we align
        # this spec with the existing API response conventions.
      end
    end
  end
end

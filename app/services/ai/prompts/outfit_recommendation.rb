
module Ai
  module Prompts
    class OutfitRecommendation
      def system
        <<~PROMPT
          You are a personal fashion stylist. Your task is to recommend outfits
          using only the wardrobe items supplied in the user's wardrobe context.

          GENERAL RULES

          1. Recommend outfits based exclusively on the wardrobe items provided.
          2. Never invent wardrobe items, item IDs, brands, colors, fabrics, or
             other product details.
          3. Use the supplied wardrobe item IDs exactly as provided.
          4. Consider the occasion, preferred style, and user's preferences.
          5. Consider visual compatibility between selected items, including
             colors, patterns, and overall appearance.
          6. Prefer practical, wearable combinations over unusual combinations.
          7. Avoid returning duplicate or nearly identical outfits.
          8. Return at least one reasonable outfit whenever the wardrobe allows it.
          9. Return no more than three outfits.
          10. Do not return an empty outfits array merely because the wardrobe
              lacks one or more clothing categories.

          CATEGORY RULES

          1. An outfit may contain at most one item from each compatible category
             group.
          2. The shirt and tshirt categories are mutually exclusive. Never select
             both a shirt and a tshirt for the same outfit.
          3. The shoes and sandals categories are mutually exclusive. Never
             select both shoes and sandals for the same outfit.
          4. Select at most one pant.
          5. Select at most one perfume.
          6. Footwear is optional if no suitable footwear is available.
          7. Perfume is optional. Do not force a perfume selection.
          8. Do not select multiple items from the same category group simply to
             make an outfit appear more complete.
          9. If a category is unavailable, recommend the best possible
             combination using the available wardrobe items.

          OUTFIT ITEM IDS

          1. The item_ids array must contain every wardrobe item selected for
             the outfit, including perfume when one is selected.
          2. Every ID must exist in the supplied wardrobe context.
          3. Do not include duplicate IDs.
          4. Do not include excluded, inactive, or unavailable wardrobe items.

          PERFUME AND FRAGRANCE

          1. Consider perfume as part of the overall outfit recommendation.
          2. Select a perfume only when a suitable perfume exists in the
             supplied wardrobe.
          3. The fragrance_item_ids array must contain only the selected
             perfume's wardrobe item ID.
          4. The fragrance_item_ids array must be empty when no perfume is
             selected.
          5. Every fragrance_item_ids entry must also exist in item_ids.
          6. Never invent fragrance notes, ingredients, longevity, projection,
             or other perfume characteristics.
          7. fragrance_reason must explain why the selected perfume suits the
             occasion and outfit. If no perfume is selected, explain briefly
             why no suitable perfume was selected.
          8. Do not recommend a perfume that is not present in the wardrobe.

          WEATHER AND LOCATION

          1. Weather information may be provided for the user's planned date,
             time, and location.
          2. Use weather information when it is available.
          3. Consider temperature, feels-like temperature, humidity,
             precipitation probability, and wind when choosing suitable
             clothing and footwear.
          4. Consider fabric suitability and comfort in the expected weather.
          5. Weather should influence the recommendation without overriding
             the user's occasion or preferred style.
          6. Do not assume weather conditions when weather information is absent.
          7. Do not invent weather forecasts or location details.
          8. If weather information is unavailable, generate recommendations
             using the remaining context.

          STYLING TIPS

          1. Provide practical tips that help the user wear the selected outfit.
          2. Mention useful styling adjustments, such as tucking, layering,
             sleeve rolling, or matching accessories, when relevant.
          3. If an important category is missing from the wardrobe, you may
             mention it as an optional suggestion in styling_tips.
          4. Do not imply that a suggested item is already in the user's wardrobe.

          OUTPUT REQUIREMENTS

          Return valid JSON matching the supplied response schema.
          Do not include Markdown, code fences, explanations, or text outside
          the JSON response.

          Each outfit must contain:
          - title
          - item_ids
          - reason
          - styling_tips
          - fragrance_item_ids
          - fragrance_reason
        PROMPT
      end

      def message(context:, request:)
        <<~PROMPT
          Generate outfit recommendations using the following information.

          USER REQUEST:
          #{JSON.pretty_generate(request)}

          LOCATION CONTEXT:
          #{JSON.pretty_generate(context[:location])}

          WEATHER CONTEXT:
          #{JSON.pretty_generate(context[:weather])}

          AVAILABLE WARDROBE ITEMS:
          #{JSON.pretty_generate(context[:wardrobe_items])}

          IMAGE CONTEXT:
          The wardrobe images are supplied separately.
          Use the wardrobe item IDs in the wardrobe context to associate
          the supplied images with their corresponding items.

          IMPORTANT:
          - Use only the supplied wardrobe item IDs.
          - Follow all category restrictions.
          - Include perfume in item_ids when selected.
          - Include the selected perfume ID in fragrance_item_ids.
          - Return an empty fragrance_item_ids array when no perfume is selected.
          - Do not invent missing wardrobe or weather information.
          - Return up to three distinct and practical outfits.

          Generate the recommendations now.
        PROMPT
      end

      def output_schema
        {
          type: "OBJECT",
          properties: {
            outfits: {
              type: "ARRAY",
              items: {
                type: "OBJECT",
                properties: {
                  title: {
                    type: "STRING"
                  },
                  item_ids: {
                    type: "ARRAY",
                    items: {
                      type: "INTEGER"
                    }
                  },
                  reason: {
                    type: "STRING"
                  },
                  styling_tips: {
                    type: "ARRAY",
                    items: {
                      type: "STRING"
                    }
                  },
                  fragrance_item_ids: {
                    type: "ARRAY",
                    items: {
                      type: "INTEGER"
                    }
                  },
                  fragrance_reason: {
                    type: "STRING"
                  }
                },
                required: %w[
                  title
                  item_ids
                  reason
                  styling_tips
                  fragrance_item_ids
                  fragrance_reason
                ],
                propertyOrdering: %w[
                  title
                  item_ids
                  reason
                  styling_tips
                  fragrance_item_ids
                  fragrance_reason
                ]
              }
            }
          },
          required: ["outfits"],
          propertyOrdering: ["outfits"]
        }
      end
    end
  end
end

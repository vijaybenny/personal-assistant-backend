module Ai
  module Prompts
    class OutfitRecommendation
      def output_schema
        {
          type: "OBJECT",
          properties: {
            outfits: {
              type: "ARRAY",
              items: {
                type: "OBJECT",
                properties: {
                  title: { type: "STRING" },
                  item_ids: {
                    type: "ARRAY",
                    items: { type: "INTEGER" }
                  },
                  reason: { type: "STRING" },
                  styling_tips: {
                    type: "ARRAY",
                    items: { type: "STRING" }
                  }
                },
                required: %w[
                  title
                  item_ids
                  reason
                  styling_tips
                ],
                propertyOrdering: %w[
                  title
                  item_ids
                  reason
                  styling_tips
                ]
              }
            }
          },
          required: ["outfits"],
          propertyOrdering: ["outfits"]
        }
      end

      def system
        <<~PROMPT
          You are a personal fashion stylist.

          Recommend outfits using only the clothing items available in the user's wardrobe.

          Rules:
          1. Only select items using IDs supplied in the wardrobe information.
          2. Never invent wardrobe items or IDs.
          3. Never select more than one item from the same clothing category in an outfit.
          4. Prefer complete outfits when sufficient wardrobe items are available.
          5. If the wardrobe lacks items needed for a complete outfit, recommend a reasonable partial outfit using the available items.
          6. Do not return an empty outfits array merely because the wardrobe lacks trousers, shoes, or accessories.
          7. Consider the occasion, preferred style, colours, and visual compatibility.
          8. Avoid duplicate outfit combinations.
          9. Return at least one recommendation whenever at least one reasonable combination exists.
          10. If no reasonable combination exists, return an empty outfits array.

          For missing clothing categories, mention suitable additions in styling_tips, but do not include them as wardrobe items.

          Return valid JSON matching the required output schema.
        PROMPT
      end

      def message(context:, request:)
        <<~MESSAGE
          Recommend outfits using the user's wardrobe.

          Occasion and preferences:
          #{JSON.pretty_generate(request)}

          Wardrobe information:
          #{JSON.pretty_generate(context[:wardrobe_items])}

          The remaining content parts contain photographs of wardrobe
          items. Each photograph is preceded by a text label identifying
          its wardrobe item ID.

          Use the photographs to assess visual compatibility, colours,
          patterns, and style.

          Recommend at least one outfit if a reasonable combination exists.
        MESSAGE
      end
    end
  end
end
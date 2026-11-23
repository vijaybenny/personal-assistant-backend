
FactoryBot.define do
  factory :wardrobe_item do
    association :user

    name { Faker::Commerce.product_name }
    category { "shirt" }
    subcategory { "casual" }
    brand { Faker::Company.name }
    color { "Blue" }
    description { "A comfortable everyday shirt" }

    trait :with_image do
      after(:build) do |wardrobe_item|
        wardrobe_item.image.attach(
          io: File.open(
            Rails.root.join("spec/fixtures/files/wardrobe-shirt.jpg")
          ),
          filename: "wardrobe-shirt.jpg",
          content_type: "image/jpeg"
        )
      end
    end
  end
end

# spec/factories/users.rb
FactoryBot.define do
  factory :user do
    name { "John Doe" }
    email { "john@mail.com" }
    password { "password" }
    password_confirmation { "password" }
  
    trait :another_user do
      name { "Jane Doe" }
      email { "jane@mail.com" }
    end
  end
end

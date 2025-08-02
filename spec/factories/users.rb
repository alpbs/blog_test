FactoryBot.define do
  factory :user do
    name { "John" }
    username { "john_doe" }
    email { Faker::Internet.email }
    external_id { rand(1..1000) }
    phone { Faker::PhoneNumber.phone_number }
    website { Faker::Internet.url }
    association :address
    association :company
  end
end

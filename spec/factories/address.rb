FactoryBot.define do
  factory :address do
    street { Faker::Address.street_address }
    city { Faker::Address.city }
    suite { Faker::Address.state }
    zipcode { Faker::Address.zip_code }
    geo { { lat: Faker::Address.latitude, lng: Faker::Address.longitude } }
  end
end
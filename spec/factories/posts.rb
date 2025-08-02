FactoryBot.define do
  factory :post do
    title { "MyString" }
    body { "MyString" }
    user { association :user }
    external_id { 1 }
  end
end

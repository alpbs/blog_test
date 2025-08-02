FactoryBot.define do
  factory :post_comment do
    post { association :post }
    external_id { 1 }
    name { "MyString" }
    email { "MyString" }
    body { "MyString" }

    trait :approved do
      state { "aprovado" }
      translated_body { "Translated body" }
    end

    trait :new do
      state { "novo" }
      translated_body { nil }
    end

    trait :rejected do
      state { "rejeitado" }
      translated_body { nil }
    end
  end
end

FactoryBot.define do
  factory :post do
    user { nil }
    body { "MyText" }
    editable { false }
  end
end

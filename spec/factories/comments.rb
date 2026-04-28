FactoryBot.define do
  factory :comment do
    body { "MyText" }
    user { nil }
    post { nil }
    edited { false }
  end
end

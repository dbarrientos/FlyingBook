FactoryBot.define do
  factory :review do
    user
    book
    score { rand(1..5) }
    description { Faker::Lorem.paragraph }
  end
end

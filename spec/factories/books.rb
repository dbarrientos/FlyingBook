FactoryBot.define do
  factory :book do
    title { Faker::Book.title }
    author { Faker::Book.author }
    description { Faker::Lorem.paragraph }

    factory :book_with_reviews do
      after(:create) do |book|
        create_list(:review, 3, book: book, user: create(:user), score: rand(1..5), description: Faker::Lorem.paragraph)
      end
    end
  end
end

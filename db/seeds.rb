# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

6.times do
    Book.find_or_create_by!(title: Faker::Book.title, description: Faker::Lorem.paragraph_by_chars(number: 800, supplemental: false), author: Faker::Book.author)
end

12.times do
    User.create(full_name: Faker::Name.name, email: Faker::Internet.email, password: Faker::Internet.password(min_length: 8))
end


Book.all.each do |book|
    users = User.all.to_a
    5.times do
        user = users.sample
        users.delete(user)
        Review.find_or_create_by!(book: book, user: user, score: rand(1..5), description: Faker::Lorem.paragraph_by_chars(number: 400, supplemental: false))
    end
end
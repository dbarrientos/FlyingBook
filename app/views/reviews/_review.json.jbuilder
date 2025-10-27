json.extract! review, :id, :score, :description, :user_id, :book_id, :created_at, :updated_at
json.url review_url(review, format: :json)

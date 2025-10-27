require 'rails_helper'

RSpec.describe Book, type: :model do
  describe '#average_review_score' do
    it 'returns "Reseñas insuficientes" when there are no reviews' do
      book = create(:book)
      expect(book.average_review_score).to eq("Reseñas insuficientes")
    end

    it 'returns "Reseñas insuficientes" with 1 review' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      
      expect(book.average_review_score).to eq("Reseñas insuficientes")
    end

    it 'returns "Reseñas insuficientes" with 2 reviews' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 4)
      
      expect(book.average_review_score).to eq("Reseñas insuficientes")
    end

    it 'calculates the average with exactly 3 reviews' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 4)
      create(:review, book: book, user: user, score: 3)
      
      expect(book.average_review_score).to eq(4.0)
    end

    it 'calculates the average with more than 3 reviews' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 4)
      create(:review, book: book, user: user, score: 3)
      create(:review, book: book, user: user, score: 2)
      
      expect(book.average_review_score).to eq(3.5)
    end

    it 'returns a rounded average with 1 decimal place' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 3)
      create(:review, book: book, user: user, score: 3)
      
      expect(book.average_review_score).to eq(3.7)
    end

    it 'calculates the average correctly with mixed scores' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 1)
      create(:review, book: book, user: user, score: 2)
      create(:review, book: book, user: user, score: 3)
      create(:review, book: book, user: user, score: 4)
      create(:review, book: book, user: user, score: 5)
      
      expect(book.average_review_score).to eq(3.0)
    end

    it 'uses cached average review score from database with 3 or more reviews' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 3)
      create(:review, book: book, user: user, score: 4)
      
      # Reload to ensure we're reading from database
      book.reload
      
      # Should return the cached value
      expect(book.average_review_score).to eq(4.0)
      expect(book.read_attribute(:average_review_score)).to eq(4.0)
    end
  end

  describe '#update_average_review_score!' do
    it 'updates the cached average review score' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 3)
      create(:review, book: book, user: user, score: 4)
      
      book.update_average_review_score!
      
      expect(book.read_attribute(:average_review_score)).to eq(4.0)
    end

    it 'updates the cache when a third review is added' do
      book = create(:book)
      user = create(:user)
      
      create(:review, book: book, user: user, score: 5)
      create(:review, book: book, user: user, score: 3)
      expect(book.read_attribute(:average_review_score)).to eq(4.0)
      
      create(:review, book: book, user: user, score: 2)
      book.reload
      expect(book.read_attribute(:average_review_score)).to eq(3.3)
    end

    it 'updates the cache when a review is destroyed and still has 3 or more reviews' do
      book = create(:book)
      user = create(:user)
      
      review1 = create(:review, book: book, user: user, score: 5)
      review2 = create(:review, book: book, user: user, score: 3)
      review3 = create(:review, book: book, user: user, score: 4)
      
      expect(book.read_attribute(:average_review_score)).to eq(4.0)
      
      review1.destroy
      book.reload
      expect(book.read_attribute(:average_review_score)).to eq(3.5)
    end

    it 'handles cache when reviews go below 3' do
      book = create(:book)
      user = create(:user)
      
      review1 = create(:review, book: book, user: user, score: 5)
      review2 = create(:review, book: book, user: user, score: 3)
      review3 = create(:review, book: book, user: user, score: 4)
      
      review3.destroy
      book.reload
      
      # Should return the message even if cached value exists
      expect(book.average_review_score).to eq("Reseñas insuficientes")
    end
  end

  describe '#valid_reviews' do
    it 'excludes reviews from banned users' do
      book = create(:book)
      normal_user = create(:user, banned: false)
      banned_user = create(:user, banned: true)
      
      create(:review, book: book, user: normal_user, score: 5)
      create(:review, book: book, user: normal_user, score: 4)
      create(:review, book: book, user: banned_user, score: 1)
      
      # Only 2 valid reviews from non-banned user
      expect(book.average_review_score).to eq("Reseñas insuficientes")
      expect(book.valid_reviews.count).to eq(2)
    end

    it 'includes only reviews from non-banned users in average calculation' do
      book = create(:book)
      normal_user1 = create(:user, banned: false)
      normal_user2 = create(:user, banned: false)
      normal_user3 = create(:user, banned: false)
      banned_user = create(:user, banned: true)
      
      create(:review, book: book, user: normal_user1, score: 5)
      create(:review, book: book, user: normal_user2, score: 4)
      create(:review, book: book, user: normal_user3, score: 3)
      create(:review, book: book, user: banned_user, score: 1) # Should be excluded
      
      # Average should be (5+4+3)/3 = 4.0, not including the banned user's review
      expect(book.average_review_score).to eq(4.0)
      expect(book.valid_reviews.count).to eq(3)
    end

    it 'returns "Reseñas insuficientes" when all reviews are from banned users' do
      book = create(:book)
      banned_user1 = create(:user, banned: true)
      banned_user2 = create(:user, banned: true)
      banned_user3 = create(:user, banned: true)
      
      create(:review, book: book, user: banned_user1, score: 5)
      create(:review, book: book, user: banned_user2, score: 4)
      create(:review, book: book, user: banned_user3, score: 3)
      
      # No valid reviews from non-banned users
      expect(book.average_review_score).to eq("Reseñas insuficientes")
      expect(book.valid_reviews.count).to eq(0)
    end

    it 'updates cache when a user is banned' do
      book = create(:book)
      user1 = create(:user, banned: false)
      user2 = create(:user, banned: false)
      user3 = create(:user, banned: false)
      user4 = create(:user, banned: false)
      
      create(:review, book: book, user: user1, score: 5)
      create(:review, book: book, user: user2, score: 4)
      create(:review, book: book, user: user3, score: 3)
      create(:review, book: book, user: user4, score: 2)
      
      expect(book.average_review_score).to eq(3.5)
      
      # Ban one of the users
      user1.update(banned: true)
      
      # Cache needs to be manually recalculated since user ban doesn't trigger review callback
      book.update_average_review_score!
      
      # Average should now be (4+3+2)/3 = 3.0
      expect(book.average_review_score).to eq(3.0)
      expect(book.valid_reviews.count).to eq(3)
    end
  end
end

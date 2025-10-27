class Book < ApplicationRecord
  has_many :reviews, dependent: :destroy

  # Constants
  MIN_REVIEWS_FOR_AVERAGE = 3
  INSUFFICIENT_REVIEWS_MESSAGE = "Reseñas insuficientes"
  DECIMAL_PRECISION = 1

  # Scopes
  scope :with_valid_reviews, -> { joins(reviews: :user).where(users: { banned: false }) }

  # Reviews from users who are not banned
  def valid_reviews
    reviews.joins(:user).merge(User.not_banned)
  end

  # Update the cached average review score
  def update_average_review_score!
    new_average = valid_reviews.average('score::integer')
    cached_value = new_average ? new_average.to_f.round(DECIMAL_PRECISION) : nil
    update_column(:average_review_score, cached_value)
  end

  def average_review_score
    valid_count = valid_reviews_count
    
    return INSUFFICIENT_REVIEWS_MESSAGE if valid_count < MIN_REVIEWS_FOR_AVERAGE
    
    return cached_average_review_score if has_cached_score?
    
    calculate_average_review_score
  end

  def valid_reviews_count
    @valid_reviews_count ||= valid_reviews.count
  end

  private

  def has_cached_score?
    persisted? && has_attribute?(:average_review_score) && cached_average_review_score.present?
  end

  def cached_average_review_score
    read_attribute(:average_review_score)
  end

  def calculate_average_review_score
    return nil if valid_reviews.empty?
    valid_reviews.average('score::integer').to_f.round(DECIMAL_PRECISION)
  end

  # Deprecated: Use average_review_score instead
  def average_review_score_with_cache
    average_review_score
  end
end

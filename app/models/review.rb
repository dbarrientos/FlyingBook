class Review < ApplicationRecord
  belongs_to :user
  belongs_to :book

  # Validations
  validates :score, presence: true, 
                    numericality: { 
                      greater_than_or_equal_to: 1, 
                      less_than_or_equal_to: 5,
                      only_integer: true
                    }
  validates :description, length: { maximum: 1000 }, allow_blank: true

  # Callbacks - Use after_commit to ensure database consistency
  after_commit :update_book_average_score_cache, on: [:create, :update, :destroy]

  private

  def update_book_average_score_cache
    return unless book&.persisted?
    
    # Use update_columns to skip validations and callbacks for performance
    book.update_average_review_score!
  rescue StandardError => e
    # Log error but don't fail the review save
    Rails.logger.error "Failed to update book average score: #{e.message}"
  end
end

require 'rails_helper'
require 'faker'

RSpec.describe Review, type: :model do
  describe 'validations' do
    describe 'score' do
      it 'requires a score' do
        review = Review.new(score: nil)
        review.valid?
        expect(review.errors[:score]).to include("can't be blank")
      end

      it 'must be between 1 and 5' do
        review = Review.new(score: 5, description: Faker::Lorem.paragraph, user: create(:user), book: create(:book))
        expect(review).to be_valid
      end

      it 'must be between 1 and 5' do
        review = Review.new(score: 1, description: Faker::Lorem.paragraph, user: create(:user), book: create(:book))
        expect(review).to be_valid
      end

      it 'rejects scores less than 1' do
        review = Review.new(score: 0, description: Faker::Lorem.paragraph, user: create(:user), book: create(:book))
        expect(review).not_to be_valid
        expect(review.errors[:score]).to include('must be greater than or equal to 1')
      end

      it 'rejects scores greater than 5' do
        review = Review.new(score: 6, description: Faker::Lorem.paragraph, user: create(:user), book: create(:book))
        expect(review).not_to be_valid
        expect(review.errors[:score]).to include('must be less than or equal to 5')
      end
    end

    describe 'description' do
      it 'allows blank description' do
        review = Review.new(score: 5, description: '', user: create(:user), book: create(:book))
        expect(review).to be_valid
      end

      it 'allows nil description' do
        review = Review.new(score: 5, description: nil, user: create(:user), book: create(:book))
        expect(review).to be_valid
      end

      it 'allows descriptions with exactly 1000 characters' do
        description = Faker::Lorem.characters(number: 1000)
        review = Review.new(score: 5, description: description, user: create(:user), book: create(:book))
        expect(review).to be_valid
      end

      it 'rejects descriptions with more than 1000 characters' do
        description = Faker::Lorem.characters(number: 1001)
        review = Review.new(score: 5, description: description, user: create(:user), book: create(:book))
        expect(review).not_to be_valid
        expect(review.errors[:description]).to include('is too long (maximum is 1000 characters)')
      end
    end
  end
end
